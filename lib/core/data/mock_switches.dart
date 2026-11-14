import 'package:get/get.dart';
import 'package:zolan/model/common/payment_channel.dart';

enum MockSessionOutcome { ok, expireNext, revokeNext, suspendNext }

enum MockDeviceIntegrity { clean, suspicious, compromised, tampered }

enum MockSendOutcome { approve, fail, timeoutAfterCommit, rateLimited, limitExceeded, stepUpRequired }

enum MockPayeeName { match, mismatch, unresolved }

enum MockBiometrics { available, unavailable, changed }

abstract final class MockSwitches {
  static const Duration lockTimeoutDefault = Duration(seconds: 60);
  static const Duration lockTimeoutShort = Duration(seconds: 5);
  static const int pinLockAfterDefault = 5;
  static const int pinLockAfterShort = 2;

  static final Rx<MockSessionOutcome> sessionOutcome = MockSessionOutcome.ok.obs;
  static final RxBool persistSession = false.obs;
  static final Rx<Duration> lockTimeout = lockTimeoutDefault.obs;
  static final RxInt pinLockAfter = pinLockAfterDefault.obs;
  static final Rx<MockDeviceIntegrity> deviceIntegrity = MockDeviceIntegrity.clean.obs;
  static final RxBool isNewDevice = false.obs;
  static final Rx<MockSendOutcome> sendOutcome = MockSendOutcome.approve.obs;
  static final Rx<MockPayeeName> payeeName = MockPayeeName.match.obs;
  static final Rx<Set<PaymentChannel>> disabledChannels = Rx<Set<PaymentChannel>>(<PaymentChannel>{});
  static final RxBool forceUpdate = false.obs;
  static final RxBool maintenance = false.obs;
  static final Rx<MockBiometrics> biometrics = MockBiometrics.available.obs;

  static void toggleChannel(PaymentChannel channel) {
    final next = {...disabledChannels.value};
    if (!next.remove(channel)) next.add(channel);
    disabledChannels.value = next;
  }

  static void reset() {
    sessionOutcome.value = MockSessionOutcome.ok;
    persistSession.value = false;
    lockTimeout.value = lockTimeoutDefault;
    pinLockAfter.value = pinLockAfterDefault;
    deviceIntegrity.value = MockDeviceIntegrity.clean;
    isNewDevice.value = false;
    sendOutcome.value = MockSendOutcome.approve;
    payeeName.value = MockPayeeName.match;
    disabledChannels.value = <PaymentChannel>{};
    forceUpdate.value = false;
    maintenance.value = false;
    biometrics.value = MockBiometrics.available;
  }
}
