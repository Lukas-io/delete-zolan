import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/auth/signup_otp_flow.dart';
import 'package:zolan/controller/common/zl_email_entry.dart';
import 'package:zolan/controller/common/zl_password_confirmation.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/format/zl_phone_format.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/core/services/zl_password_policy.dart';
import 'package:zolan/core/services/zl_pin_entry_flow.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/auth/business_signup.dart';
import 'package:zolan/model/auth/signup_draft.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/auth/password_policy.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class SignupController extends GetxController with ZlEmailEntry, ZlPasswordConfirmation {
  SignupController(this._repository, this._users, this._session);

  final SessionRepository _repository;
  final UserRepository _users;
  final SessionController _session;
  late final ZlPasswordPolicy _policy = ZlPasswordPolicy(_repository, accountType: accountType);
  late final SignupOtpFlow otp = SignupOtpFlow(_repository, () => trimmedEmail);
  final ZlPinEntryFlow _pin = ZlPinEntryFlow();

  @override
  void onInit() {
    super.onInit();
    unawaited(_policy.load());
    if (isBusiness) unawaited(loadBusinessOptions());
  }

  final Rx<SignupStep> step = SignupStep.nationality.obs;
  final RxnString country = RxnString(ZlCountries.to.defaultCountry.name);
  final RxString countryDialCode = ZlCountries.to.defaultCountry.dial.obs;
  final RxBool isPhoneTouched = false.obs;
  final RxString businessName = ''.obs;
  final RxString firstName = ''.obs;
  final RxString middleName = ''.obs;
  final Rxn<BusinessOption> interest = Rxn<BusinessOption>();
  final Rxn<BusinessOption> referralSource = Rxn<BusinessOption>();
  final Rxn<BusinessSignupOptions> businessOptions = Rxn<BusinessSignupOptions>();

  final RxString lastName = ''.obs;
  final RxString phone = ''.obs;

  final Rxn<ZlFieldFailure> passwordServerError = Rxn<ZlFieldFailure>();
  final Rx<LoadState> signUpState = LoadState.idle.obs;
  final Rx<LoadState> pinState = LoadState.idle.obs;
  final Rx<LoadState> finishState = LoadState.idle.obs;

  ZlApiException? failure;

  AccountType get accountType => _session.accountType.value ?? AccountType.individual;

  bool get isBusiness => accountType == AccountType.business;

  bool get isFirstStep => step.value.previous == null;

  SignupDraft get draft => SignupDraft(
    fullName: [
      firstName.value,
      middleName.value,
      lastName.value,
    ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(' '),
    email: trimmedEmail,
    phone: phoneDigits,
    countryDialCode: countryDialCode.value,
    country: country.value ?? '',
    password: password.value,
    acceptedTerms: true,
  );

  String get phoneDigits => ZlPhoneFormat.nationalDigits(phone.value, countryDialCode.value);

  String get phoneE164 => ZlPhoneFormat.e164(countryDialCode.value, phone.value);

  bool get canContinueNationality => country.value != null;

  bool get canContinueEmail => isEmailAccepted;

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

  bool get canContinuePassword => areRulesMet && passwordsMatch;

  bool canContinue(SignupStep target) => switch (target) {
    SignupStep.nationality => canContinueNationality,
    SignupStep.email => canContinueEmail,
    SignupStep.details => canContinueDetails,
    SignupStep.password => canContinuePassword,
    SignupStep.otp || SignupStep.pin || SignupStep.pinConfirm => false,
  };

  bool isContinueLoading(SignupStep target) => target == SignupStep.password && signUpState.value == LoadState.loading;

  Rxn<ZlFieldFailure> get pinError => _pin.error;

  RxInt get pinMismatches => _pin.errorCount;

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

  void setPhone(String value) {
    phone.value = value;
    isPhoneTouched.value = false;
  }

  void touchPhone() => isPhoneTouched.value = true;

  Future<void> loadBusinessOptions() async {
    if (businessOptions.value != null) return;
    try {
      businessOptions.value = await _repository.getBusinessSignupOptions();
    } on ZlApiException catch (error) {
      failure = error;
    }
  }

  Future<bool> createAccount() async {
    failure = null;
    passwordServerError.value = null;
    signUpState.value = LoadState.loading;
    try {
      await _repository.signUp(draft, accountType: accountType, business: _businessDetails);
      clearPasswords();
      signUpState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failure = error;
      if (error.code == ZlErrorCode.emailAlreadyExists) {
        emailServerError.value = const ZlFieldFailure(ZlFieldIssue.emailTaken);
      } else {
        passwordServerError.value = ZlFieldFailure.server(error.message);
      }
      signUpState.value = LoadState.failed;
      return false;
    }
  }

  void startPin(String pin) => _pin.start(pin);

  void clearPinError() => _pin.clearError();

  Future<bool> confirmPin(String pin) async {
    pinState.value = LoadState.loading;
    final result = await _pin.confirm(pin, _repository.setPin);
    failure = _pin.failure;
    final rejection = failure;
    if (result == ZlPinEntryResult.failed && rejection != null) _pin.reject(ZlFieldFailure.server(rejection.message));
    pinState.value = result == ZlPinEntryResult.committed ? LoadState.loaded : LoadState.failed;
    return result == ZlPinEntryResult.committed;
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

  @override
  void onClose() {
    clearPasswords();
    _pin.reset();
    super.onClose();
  }
}
