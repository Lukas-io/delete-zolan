import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let secureWindow = ZolanSecureWindow()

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
  private var coverEnabled = true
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
