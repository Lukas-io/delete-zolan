import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

class ZlPush extends GetxService {
  ZlPush(this._session);

  final SessionController _session;
  static const String _registeredKey = 'push.registered';

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final GetStorage _storage = GetStorage();
  final List<StreamSubscription<Object?>> _subscriptions = [];
  Worker? _statusWorker;
  bool _hasPendingOpen = false;

  String? installationId;

  @override
  void onInit() {
    super.onInit();
    _subscriptions
      ..add(FirebaseMessaging.onMessage.listen(_onForeground))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen(_onOpened))
      ..add(_messaging.onRegistered.listen(_onRegistered))
      ..add(_messaging.onUnregistered.listen(_onUnregistered));
    _statusWorker = ever<AuthStatus>(_session.status, _onStatus);
    unawaited(
      _messaging.getInitialMessage().then((message) {
        if (message != null) _onOpened(message);
      }),
    );
    _onStatus(_session.status.value);
  }

  Future<void> _onStatus(AuthStatus status) async {
    switch (status) {
      case AuthStatus.signedIn:
        await _register();
        _openPending();
      case AuthStatus.signedOut:
        await _unregister();
      case AuthStatus.unknown || AuthStatus.onboardingRequired || AuthStatus.locked:
        return;
    }
  }

  Future<bool> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission();
      return settings.authorizationStatus != AuthorizationStatus.denied;
    } on Object catch (error, stack) {
      ZlLog.error(error, stack);
      return false;
    }
  }

  Future<void> _register() async {
    if (!await requestPermission()) return;
    try {
      await _messaging.register();
    } on Object catch (error, stack) {
      ZlLog.error(error, stack);
    }
  }

  Future<void> _unregister() async {
    if (_storage.read<bool>(_registeredKey) != true) return;
    try {
      await _messaging.unregister();
    } on Object catch (error, stack) {
      ZlLog.error(error, stack);
    }
  }

  void _onRegistered(String id) {
    if (id == installationId) return;
    installationId = id;
    unawaited(_storage.write(_registeredKey, true));
    ZlLog.debug('push.registered');
    // TODO(api): GAPS S16, save the installation id on the server once the endpoint exists
  }

  void _onUnregistered(String id) {
    if (id == installationId) installationId = null;
    unawaited(_storage.write(_registeredKey, false));
    ZlLog.debug('push.unregistered');
    // TODO(api): GAPS S16, remove the installation id from the server once the endpoint exists
  }

  void _onForeground(RemoteMessage message) {
    final notification = message.notification;
    final text = notification?.body ?? notification?.title;
    if (text == null || !_session.isSignedIn) return;
    ZlToast.show(text);
  }

  void _onOpened(RemoteMessage message) {
    // TODO(api): GAPS S16, route by the payload once the server defines it; the list is the fallback
    _hasPendingOpen = true;
    _openPending();
  }

  void _openPending() {
    if (!_hasPendingOpen || !_session.isSignedIn) return;
    _hasPendingOpen = false;
    unawaited(ZolanRouter.router.push<void>(HomeRoutes.notifications));
  }

  @override
  void onClose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _statusWorker?.dispose();
    super.onClose();
  }
}
