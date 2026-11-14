import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/format/zl_phone_format.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/model/auth/signup_draft.dart';
import 'package:zolan/model/auth/signup_password_rule.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/common/load_state.dart';

class SignupController extends GetxController {
  SignupController(this._repository, this._users, this._session);

  static const int otpLength = 6;
  static const int pinLength = 6;
  static const Duration resendWindow = Duration(seconds: 30);

  static const String _scopeName = 'signup';
  static const String defaultCountry = 'Nigeria';

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final SessionRepository _repository;
  final UserRepository _users;
  final SessionController _session;

  final Rx<SignupStep> step = SignupStep.nationality.obs;
  final RxnString country = RxnString(defaultCountry);
  final RxString countryDialCode = SignupDraft().countryDialCode.obs;
  final RxString email = ''.obs;
  final RxBool isEmailTouched = false.obs;
  final RxBool isPhoneTouched = false.obs;
  final RxnString emailServerError = RxnString();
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

  final RxnString otpError = RxnString();
  final RxInt otpFailures = 0.obs;
  final Rxn<DateTime> resendUntil = Rxn<DateTime>();

  final RxnString pinError = RxnString();
  final RxInt pinMismatches = 0.obs;

  String? failureMessage;

  String _firstPin = '';

  bool get isFirstStep => step.value.previous == null;

  bool get isCountingDown => resendUntil.value?.isAfter(DateTime.now()) ?? false;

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

  bool get isEmailValid => _emailPattern.hasMatch(email.value.trim());

  bool get canContinueNationality => country.value != null;

  bool get canContinueEmail => isEmailValid && emailServerError.value == null;

  String? get emailError {
    if (emailServerError.value != null) return emailServerError.value;
    if (isEmailTouched.value && email.value.isNotEmpty && !isEmailValid) return AuthSignupCopy.emailInvalid;
    return null;
  }

  bool get canContinueDetails =>
      firstName.value.trim().isNotEmpty && lastName.value.trim().isNotEmpty && isPhoneComplete;

  bool get isPhoneComplete => ZlPhoneFormat.isComplete(phone.value, countryDialCode.value);

  String? get phoneError {
    if (ZlPhoneFormat.isTooLong(phone.value, countryDialCode.value)) return AuthSignupCopy.phoneInvalid;
    if (isPhoneTouched.value && phone.value.isNotEmpty && !isPhoneComplete) {
      return AuthSignupCopy.phoneInvalid;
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

  String? get confirmPasswordError {
    final typed = confirmPassword.value;
    if (typed.isEmpty || passwordsMatch || typed.length < password.value.length) return null;
    return AuthSignupCopy.passwordMismatch;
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
    resendUntil.value = null;
    pinError.value = null;
    pinMismatches.value = 0;
    failureMessage = null;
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
    failureMessage = null;
    otpRequestState.value = LoadState.loading;
    try {
      await _repository.requestOtp(email.value.trim());
      otpRequestState.value = LoadState.loaded;
      _startCountdown();
      return true;
    } on ZlApiException catch (error) {
      failureMessage = error.message;
      otpRequestState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> resendOtp() async {
    if (isCountingDown) return false;
    return requestOtp();
  }

  Future<bool> verifyOtp(String code) async {
    failureMessage = null;
    otpState.value = LoadState.loading;
    try {
      final isValid = await _repository.verifyOtp(destination: email.value.trim(), code: code);
      if (!isValid) {
        otpError.value = AuthSignupCopy.invalidCode;
        otpFailures.value++;
        otpState.value = LoadState.failed;
        return false;
      }
      otpError.value = null;
      otpState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failureMessage = error.message;
      otpState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> createAccount() async {
    failureMessage = null;
    signUpState.value = LoadState.loading;
    try {
      await _repository.signUp(draft);
      clearPasswords();
      signUpState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failureMessage = error.message;
      emailServerError.value = AuthSignupCopy.emailTaken;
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
      pinError.value = AuthSignupCopy.pinMismatch;
      pinMismatches.value++;
      return false;
    }
    failureMessage = null;
    pinState.value = LoadState.loading;
    try {
      await _repository.setPin(pin);
      _firstPin = '';
      pinState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failureMessage = error.message;
      pinState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> finish() async {
    failureMessage = null;
    finishState.value = LoadState.loading;
    try {
      final profile = await _users.getProfile();
      _session.signedIn(profile);
      finishState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failureMessage = error.message;
      finishState.value = LoadState.failed;
      return false;
    }
  }

  void _startCountdown() => resendUntil.value = DateTime.now().add(resendWindow);

  @override
  void onClose() {
    ZlUserScope.unregister(_scopeName);
    clearPasswords();
    _firstPin = '';
    super.onClose();
  }
}
