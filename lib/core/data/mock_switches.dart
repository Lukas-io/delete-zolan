import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/common/payment_channel.dart';

enum MockSessionOutcome { ok, expireNext, revokeNext, suspendNext }

enum MockDeviceIntegrity { clean, suspicious, compromised, tampered }

enum MockSendOutcome { approve, fail, timeoutAfterCommit, stillProcessing, rateLimited, limitExceeded, stepUpRequired }

enum MockPayeeName { match, mismatch, unresolved }

enum MockKycReview { approve, reject }

enum MockBiometrics { available, unavailable, changed }

enum MockDenialReason {
  kycTierRequired(ZlErrorCode.kycTierRequired),
  channelDisabled(ZlErrorCode.channelDisabled),
  deviceRestricted(ZlErrorCode.deviceRestricted),
  upgradeRequired(ZlErrorCode.upgradeRequired);

  const MockDenialReason(this.code);

  final ZlErrorCode code;
}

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
  static final RxBool forceCaptured = false.obs;
  static final Rx<Map<GuardedAction, MockDenialReason>> deniedActions = Rx<Map<GuardedAction, MockDenialReason>>({});
  static final RxBool permissionsUnavailable = false.obs;
  static final RxBool mismatchedDepositAddress = false.obs;
  static final RxBool convertDisabled = false.obs;
  static final RxBool usdAccountComingSoon = false.obs;
  static final RxBool configNotice = false.obs;
  static final RxBool twoFactorInvalidCode = false.obs;
  static final RxBool kybSubmitFails = false.obs;
  static final RxBool kybAutoVerify = true.obs;
  static final RxBool teamAddFails = false.obs;
  static final RxBool teamEmpty = false.obs;
  static final Rx<MockKycReview> kycReview = MockKycReview.approve.obs;
  static final RxBool kycSubmitFails = false.obs;

  static const String mismatchedAddressSample = 'not-a-valid-address';

  static String depositAddressOf(String address) => mismatchedDepositAddress.value ? mismatchedAddressSample : address;

  static void setDenial(GuardedAction action, MockDenialReason? reason) {
    final next = {...deniedActions.value};
    if (reason == null) {
      next.remove(action);
    } else {
      next[action] = reason;
    }
    deniedActions.value = next;
  }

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
    forceCaptured.value = false;
    deniedActions.value = {};
    permissionsUnavailable.value = false;
    mismatchedDepositAddress.value = false;
    convertDisabled.value = false;
    usdAccountComingSoon.value = false;
    configNotice.value = false;
    twoFactorInvalidCode.value = false;
    kybSubmitFails.value = false;
    kybAutoVerify.value = true;
    teamAddFails.value = false;
    teamEmpty.value = false;
    kycReview.value = MockKycReview.approve;
    kycSubmitFails.value = false;
  }
}
