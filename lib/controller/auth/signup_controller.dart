import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/format/zl_phone_format.dart';
import 'package:zolan/core/services/zl_password_policy.dart';
import 'package:zolan/core/services/zl_resend_countdown.dart';
import 'package:zolan/core/validation/zl_email.dart';
import 'package:zolan/core/validation/zl_pin.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/auth/business_signup.dart';
import 'package:zolan/model/auth/signup_draft.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/auth/password_policy.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

// TODO(suggest): split the otp and pin steps out of this controller, it is over 250 lines
class SignupController extends GetxController {
  SignupController(this._repository, this._users, this._session);

  static const int otpLength = 6;
  static const int pinLength = ZlPin.length;

  static const String defaultCountry = 'Nigeria';

  final SessionRepository _repository;
  final UserRepository _users;
  final SessionController _session;
  late final ZlPasswordPolicy _policy = ZlPasswordPolicy(_repository, accountType: accountType);

  @override
  void onInit() {
    super.onInit();
    unawaited(_policy.load());
    if (isBusiness) unawaited(loadBusinessOptions());
  }

  final Rx<SignupStep> step = SignupStep.nationality.obs;
  final RxnString country = RxnString(defaultCountry);
  final RxString countryDialCode = SignupDraft().countryDialCode.obs;
  final RxString email = ''.obs;
  final RxBool isEmailTouched = false.obs;
  final RxBool isPhoneTouched = false.obs;
  final Rxn<ZlFieldFailure> emailServerError = Rxn<ZlFieldFailure>();
  final RxString businessName = ''.obs;
  final RxString firstName = ''.obs;
  final RxString middleName = ''.obs;
  final Rxn<BusinessOption> interest = Rxn<BusinessOption>();
  final Rxn<BusinessOption> referralSource = Rxn<BusinessOption>();
  final Rxn<BusinessSignupOptions> businessOptions = Rxn<BusinessSignupOptions>();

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

  AccountType get accountType => _session.accountType.value ?? AccountType.individual;

  bool get isBusiness => accountType == AccountType.business;

  bool get isFirstStep => step.value.previous == null;

  bool get isCountingDown => resend.isActive;

  SignupDraft get draft => SignupDraft(
    fullName: [firstName.value, middleName.value, lastName.value]
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' '),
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
      firstName.value.trim().isNotEmpty &&
      lastName.value.trim().isNotEmpty &&
      isPhoneComplete &&
      (!isBusiness || _isBusinessDetailsComplete);

  bool get _isBusinessDetailsComplete =>
      businessName.value.trim().isNotEmpty && interest.value != null && referralSource.value != null;

  BusinessSignupDetails? get _businessDetails => isBusiness && _isBusinessDetailsComplete
      ? BusinessSignupDetails(
          businessName: businessName.value,
          middleName: middleName.value.trim(),
          primaryInterestId: interest.value!.id,
          referralSourceId: referralSource.value!.id,
        )
      : null;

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

  List<PasswordRule> get passwordRules => _policy.rules;

  bool isRuleMet(PasswordRule rule) => _policy.isMet(rule, password.value);

  bool get areRulesMet => _policy.isSatisfiedBy(password.value);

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

  void clearPasswords() {
    password.value = '';
    confirmPassword.value = '';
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

  Future<void> loadBusinessOptions() async {
    if (businessOptions.value != null) return;
    try {
      businessOptions.value = await _repository.getBusinessSignupOptions();
    } on ZlApiException catch (error) {
      failure = error;
    }
  }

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

  // TODO(design): N2 wrong or expired code, email already used and too many attempts show inline text only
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
      await _repository.signUp(draft, accountType: accountType, business: _businessDetails);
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
    clearPasswords();
    _firstPin = '';
    super.onClose();
  }
}
