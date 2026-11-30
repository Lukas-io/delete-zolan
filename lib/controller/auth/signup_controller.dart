import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/format/zl_phone_format.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/core/services/zl_resend_countdown.dart';
import 'package:zolan/core/validation/zl_email.dart';
import 'package:zolan/core/validation/zl_pin.dart';
import 'package:zolan/model/auth/signup_draft.dart';
import 'package:zolan/model/auth/signup_password_rule.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class SignupController extends GetxController {
  SignupController(this._repository, this._users, this._session);

  static const int otpLength = 6;
  static const int pinLength = ZlPin.length;

  static const String _scopeName = 'signup';
  static const String defaultCountry = 'Nigeria';

  final SessionRepository _repository;
  final UserRepository _users;
  final SessionController _session;

  final Rx<SignupStep> step = SignupStep.nationality.obs;
  final RxnString country = RxnString(defaultCountry);
  final RxString countryDialCode = SignupDraft().countryDialCode.obs;
  final RxString email = ''.obs;
  final RxBool isEmailTouched = false.obs;
  final RxBool isPhoneTouched = false.obs;
  final Rxn<ZlFieldFailure> emailServerError = Rxn<ZlFieldFailure>();
  final RxString firstName = ''.obs;
  final RxString lastName = ''.obs;
  final RxString phone = ''.obs;
  final RxString password = ''.obs;
  final RxString confirmPassword = ''.obs;

  final Rx<LoadState> otpRequestState = LoadState.idle.obs;
  final Rx<LoadState> otpState = LoadState.idle.obs;
  final Rx<LoadState> signUpState = LoadState.idle.obs;
  final Rx<LoadState> pinState = LoadState.idle.obs;
  final Rx<LoadState> finishState = LoadState.idle.obs;

  final Rxn<ZlFieldFailure> otpError = Rxn<ZlFieldFailure>();
  final RxInt otpFailures = 0.obs;
  final ZlResendCountdown resend = ZlResendCountdown();

  final Rxn<ZlFieldFailure> pinError = Rxn<ZlFieldFailure>();
  final RxInt pinMismatches = 0.obs;

  ZlApiException? failure;

  String _firstPin = '';

  bool get isFirstStep => step.value.previous == null;

  bool get isCountingDown => resend.isActive;

  SignupDraft get draft => SignupDraft(
    fullName: '${firstName.value.trim()} ${lastName.value.trim()}'.trim(),
    email: email.value.trim(),
    phone: phoneDigits,
    countryDialCode: countryDialCode.value,
    country: country.value ?? '',
    password: password.value,
    acceptedTerms: true,
  );

  String get phoneDigits => ZlPhoneFormat.nationalDigits(phone.value, countryDialCode.value);

  String get phoneE164 => ZlPhoneFormat.e164(countryDialCode.value, phone.value);

  bool get isEmailValid => ZlEmail.isValid(email.value.trim());

  bool get canContinueNationality => country.value != null;

  bool get canContinueEmail => isEmailValid && emailServerError.value == null;

  ZlFieldFailure? get emailError {
    if (emailServerError.value != null) return emailServerError.value;
    if (isEmailTouched.value && email.value.isNotEmpty && !isEmailValid) {
      return const ZlFieldFailure(ZlFieldIssue.emailInvalid);
    }
    return null;
  }

  bool get canContinueDetails =>
      firstName.value.trim().isNotEmpty && lastName.value.trim().isNotEmpty && isPhoneComplete;

  bool get isPhoneComplete => ZlPhoneFormat.isComplete(phone.value, countryDialCode.value);

  ZlFieldFailure? get phoneError {
    if (ZlPhoneFormat.isTooLong(phone.value, countryDialCode.value)) {
      return const ZlFieldFailure(ZlFieldIssue.phoneInvalid);
    }
    if (isPhoneTouched.value && phone.value.isNotEmpty && !isPhoneComplete) {
      return const ZlFieldFailure(ZlFieldIssue.phoneInvalid);
    }
    return null;
  }

  bool isRuleMet(SignupPasswordRule rule) => rule.isMet(password.value);

  bool get areRulesMet => SignupPasswordRule.values.every(isRuleMet);

  bool get passwordsMatch => password.value == confirmPassword.value;

  bool get canContinuePassword => areRulesMet && passwordsMatch;

  bool canContinue(SignupStep target) => switch (target) {
    SignupStep.nationality => canContinueNationality,
    SignupStep.email => canContinueEmail,
    SignupStep.details => canContinueDetails,
    SignupStep.password => canContinuePassword,
    SignupStep.otp || SignupStep.pin || SignupStep.pinConfirm => false,
  };

  bool isContinueLoading(SignupStep target) => target == SignupStep.password && signUpState.value == LoadState.loading;

  ZlFieldFailure? get confirmPasswordError {
    final typed = confirmPassword.value;
    if (typed.isEmpty || passwordsMatch || typed.length < password.value.length) return null;
    return const ZlFieldFailure(ZlFieldIssue.passwordMismatch);
  }

  @override
  void onInit() {
    super.onInit();
    ZlUserScope.register(_scopeName, reset);
  }

  void clearPasswords() {
    password.value = '';
    confirmPassword.value = '';
  }

  void reset() {
    step.value = SignupStep.nationality;
    country.value = defaultCountry;
    countryDialCode.value = SignupDraft().countryDialCode;
    email.value = '';
    isEmailTouched.value = false;
    emailServerError.value = null;
    firstName.value = '';
    lastName.value = '';
    phone.value = '';
    isPhoneTouched.value = false;
    password.value = '';
    confirmPassword.value = '';
    otpRequestState.value = LoadState.idle;
    otpState.value = LoadState.idle;
    signUpState.value = LoadState.idle;
    pinState.value = LoadState.idle;
    finishState.value = LoadState.idle;
    otpError.value = null;
    otpFailures.value = 0;
    resend.clear();
    pinError.value = null;
    pinMismatches.value = 0;
    failure = null;
    _firstPin = '';
  }

  void goNext() {
    final next = step.value.next;
    if (next != null) step.value = next;
  }

  void goBack() {
    final previous = step.value.previous;
    if (previous != null) step.value = previous;
  }

  void goTo(SignupStep target) => step.value = target;

  void selectCountry(String name, String dialCode) {
    country.value = name;
    countryDialCode.value = dialCode;
  }

  void setEmail(String value) {
    email.value = value;
    isEmailTouched.value = false;
    emailServerError.value = null;
  }

  void setPhone(String value) {
    phone.value = value;
    isPhoneTouched.value = false;
  }

  void touchPhone() => isPhoneTouched.value = true;

  void touchEmail() => isEmailTouched.value = true;

  void clearOtpError() => otpError.value = null;

  Future<bool> requestOtp() async {
    failure = null;
    otpRequestState.value = LoadState.loading;
    try {
      await _repository.requestOtp(email.value.trim());
      otpRequestState.value = LoadState.loaded;
      _startCountdown();
      return true;
    } on ZlApiException catch (error) {
      failure = error;
      otpRequestState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> resendOtp() async {
    if (isCountingDown) return false;
    return requestOtp();
  }

  Future<bool> verifyOtp(String code) async {
    failure = null;
    otpState.value = LoadState.loading;
    try {
      final isValid = await _repository.verifyOtp(destination: email.value.trim(), code: code);
      if (!isValid) {
        otpError.value = const ZlFieldFailure(ZlFieldIssue.otpInvalid);
        otpFailures.value++;
        otpState.value = LoadState.failed;
        return false;
      }
      otpError.value = null;
      otpState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failure = error;
      otpState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> createAccount() async {
    failure = null;
    signUpState.value = LoadState.loading;
    try {
      await _repository.signUp(draft);
      clearPasswords();
      signUpState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failure = error;
      emailServerError.value = const ZlFieldFailure(ZlFieldIssue.emailTaken);
      signUpState.value = LoadState.failed;
      return false;
    }
  }

  void startPin(String pin) {
    _firstPin = pin;
    pinError.value = null;
  }

  void clearPinError() => pinError.value = null;

  Future<bool> confirmPin(String pin) async {
    if (pin != _firstPin) {
      pinError.value = const ZlFieldFailure(ZlFieldIssue.pinMismatch);
      pinMismatches.value++;
      return false;
    }
    failure = null;
    pinState.value = LoadState.loading;
    try {
      await _repository.setPin(pin);
      _firstPin = '';
      pinState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failure = error;
      pinState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> finish() async {
    failure = null;
    finishState.value = LoadState.loading;
    try {
      final profile = await _users.getProfile();
      _session.signedIn(profile);
      finishState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failure = error;
      finishState.value = LoadState.failed;
      return false;
    }
  }

  void _startCountdown() => resend.start();

  @override
  void onClose() {
    ZlUserScope.unregister(_scopeName);
    clearPasswords();
    _firstPin = '';
    super.onClose();
  }
}
