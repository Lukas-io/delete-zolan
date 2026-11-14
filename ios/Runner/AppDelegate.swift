import Flutter
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let secureWindow = ZolanSecureWindow()
  private let clipboard = ZolanClipboard()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ application: UIApplication,
    shouldAllowExtensionPointIdentifier extensionPointIdentifier: UIApplication.ExtensionPointIdentifier
  ) -> Bool {
    return extensionPointIdentifier != .keyboard
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let messenger = engineBridge.pluginRegistry.registrar(forPlugin: "ZolanSecureWindow")?.messenger() {
      secureWindow.register(with: messenger)
      clipboard.register(with: messenger)
    }
  }
}

final class ZolanEventStream: NSObject, FlutterStreamHandler {
  var sink: FlutterEventSink?

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }
}

final class ZolanSecureWindow: NSObject {
  private static let coverTag = 0x5A4C
  private static let coverFallbackSeconds: TimeInterval = 1.5
  private var coverEnabled = true
  private var holdsCoverOnResume = false
  private var coverFallback: Timer?
  private let captured = ZolanEventStream()
  private let screenshots = ZolanEventStream()

  override init() {
    super.init()
    let center = NotificationCenter.default
    center.addObserver(self, selector: #selector(sceneDidEnterBackground(_:)), name: UIScene.didEnterBackgroundNotification, object: nil)
    center.addObserver(self, selector: #selector(sceneDidActivate(_:)), name: UIScene.didActivateNotification, object: nil)
    center.addObserver(self, selector: #selector(captureChanged), name: UIScreen.capturedDidChangeNotification, object: nil)
    center.addObserver(self, selector: #selector(screenshotTaken), name: UIApplication.userDidTakeScreenshotNotification, object: nil)
  }

  func register(with messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "zolan/secure_window", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    FlutterMethodChannel(name: "zolan/app_lock", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in self?.handleAppLock(call, result) }
    FlutterEventChannel(name: "zolan/secure_window/captured", binaryMessenger: messenger)
      .setStreamHandler(captured)
    FlutterEventChannel(name: "zolan/secure_window/screenshot", binaryMessenger: messenger)
      .setStreamHandler(screenshots)
  }

  private func handle(_ call: FlutterMethodCall, _ result: FlutterResult) {
    switch call.method {
    case "protectApp":
      coverEnabled = true
      result(nil)
    case "setCoverEnabled":
      coverEnabled = (call.arguments as? [String: Any])?["enabled"] as? Bool ?? true
      if !coverEnabled { removeCovers() }
      result(nil)
    case "setSecure":
      result(nil)
    case "isCaptured":
      result(isCaptured)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handleAppLock(_ call: FlutterMethodCall, _ result: FlutterResult) {
    switch call.method {
    case "holdCoverOnResume":
      holdsCoverOnResume = true
      result(nil)
    case "releaseCover":
      releaseCover()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private var windowScenes: [UIWindowScene] {
    UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
  }

  private var isCaptured: Bool {
    windowScenes.contains { $0.screen.isCaptured }
  }

  @objc private func captureChanged() {
    captured.sink?(isCaptured)
  }

  @objc private func screenshotTaken() {
    screenshots.sink?(nil)
  }

  @objc private func sceneDidEnterBackground(_ notification: Notification) {
    guard coverEnabled, let scene = notification.object as? UIWindowScene else { return }
    for window in scene.windows where window.viewWithTag(Self.coverTag) == nil {
      window.addSubview(makeCover(frame: window.bounds))
    }
  }

  @objc private func sceneDidActivate(_ notification: Notification) {
    guard holdsCoverOnResume else {
      removeCovers()
      return
    }
    coverFallback?.invalidate()
    coverFallback = Timer.scheduledTimer(withTimeInterval: Self.coverFallbackSeconds, repeats: false) { [weak self] _ in
      self?.removeCovers()
    }
  }

  private func releaseCover() {
    coverFallback?.invalidate()
    coverFallback = nil
    removeCovers()
  }

  private func removeCovers() {
    for scene in windowScenes {
      for window in scene.windows {
        window.viewWithTag(Self.coverTag)?.removeFromSuperview()
      }
    }
  }

  private func makeCover(frame: CGRect) -> UIView {
    let cover = UIVisualEffectView(effect: UIBlurEffect(style: .systemThickMaterial))
    cover.frame = frame
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    cover.tag = Self.coverTag
    return cover
  }
}

final class ZolanClipboard: NSObject {
  private var changeCount: Int?
  private var setCount = 0
  private var lifetime: TimeInterval = 60

  func register(with messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "zolan/clipboard", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
  }

  private func handle(_ call: FlutterMethodCall, _ result: FlutterResult) {
    switch call.method {
    case "copySensitive":
      guard let arguments = call.arguments as? [String: Any], let value = arguments["value"] as? String else {
        result(FlutterError(code: "bad_arguments", message: "value is required", details: nil))
        return
      }
      lifetime = (arguments["lifetimeSeconds"] as? Double) ?? 60
      copySensitive(value)
      result(nil)
    case "clearIfOurs":
      clearIfOurs()
      result(nil)
    case "debugReadout":
      result(readout())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func copySensitive(_ value: String) {
    let pasteboard = UIPasteboard.general
    pasteboard.setItems(
      [[UTType.utf8PlainText.identifier: value]],
      options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(lifetime)]
    )
    changeCount = pasteboard.changeCount
    setCount += 1
  }

  private func clearIfOurs() {
    guard let changeCount, UIPasteboard.general.changeCount == changeCount else { return }
    UIPasteboard.general.items = []
    self.changeCount = nil
  }

  private func readout() -> [String: Any] {
    let isOurs = changeCount.map { UIPasteboard.general.changeCount == $0 } ?? false
    return [
      "platform": "ios",
      "setCount": setCount,
      "isOurs": isOurs,
      "localOnly": true,
      "expires": true,
      "lifetimeSeconds": Int(lifetime),
    ]
  }
}
