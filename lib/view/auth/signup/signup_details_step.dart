import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_option_sheet.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_pickers.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/auth/business_signup.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/common/zl_country.dart';
import 'package:zolan/view/auth/signup/signup_step_layout.dart';
import 'package:zolan/view/auth/signup/signup_step_actions.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/view/common/zl_rx_text.dart';

class SignupDetailsStep extends StatefulWidget {
  const SignupDetailsStep({super.key});

  @override
  State<SignupDetailsStep> createState() => _SignupDetailsStepState();
}

class _SignupDetailsStepState extends State<SignupDetailsStep> with SignupStepAction<SignupDetailsStep> {
  final SignupController _controller = Get.find<SignupController>();
  late final ZlRxText _businessName = ZlRxText(_controller.businessName);
  late final ZlRxText _firstName = ZlRxText(_controller.firstName);
  late final ZlRxText _middleName = ZlRxText(_controller.middleName);
  late final ZlRxText _lastName = ZlRxText(_controller.lastName);
  late final ZlRxText _phone = ZlRxText(_controller.phone);
  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _middleNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();

  @override
  SignupStep get actionStep => SignupStep.details;

  @override
  ZlTapCallback get action => _next;

  @override
  void initState() {
    super.initState();
    _phoneFocus.addListener(_touchOnBlur);
  }

  @override
  void dispose() {
    _phoneFocus.removeListener(_touchOnBlur);
    _businessName.dispose();
    _firstName.dispose();
    _middleName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _firstNameFocus.dispose();
    _middleNameFocus.dispose();
    _lastNameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  void _touchOnBlur() {
    if (!_phoneFocus.hasFocus) _controller.touchPhone();
  }

  ZlCountry get _country => ZlCountries.to.byDial(_controller.countryDialCode.value);

  Future<void> _pickDialCode() async {
    final picked = await showZlCountrySheet(
      context,
      title: AuthSignupCopy.dialSheetTitle,
      selected: _country,
      showsDial: true,
    );
    if (picked == null) return;
    _controller.countryDialCode.value = picked.dial;
  }

  Future<void> _pickInterest() async {
    final options = await _businessOptions();
    if (options == null || !mounted) return;
    final picked = await showZlOptionSheet<BusinessOption>(
      context,
      title: AuthSignupCopy.interestLabel,
      options: options.interests,
      labelOf: (option) => option.label,
      selected: _controller.interest.value,
    );
    if (picked != null) _controller.interest.value = picked;
  }

  Future<void> _pickReferral() async {
    final options = await _businessOptions();
    if (options == null || !mounted) return;
    final picked = await showZlOptionSheet<BusinessOption>(
      context,
      title: AuthSignupCopy.referralLabel,
      options: options.referralSources,
      labelOf: (option) => option.label,
      selected: _controller.referralSource.value,
    );
    if (picked != null) _controller.referralSource.value = picked;
  }

  Future<BusinessSignupOptions?> _businessOptions() async {
    await _controller.loadBusinessOptions();
    final options = _controller.businessOptions.value;
    if (options == null) ZlToast.error(_controller.failure?.message ?? AuthSignupCopy.genericError);
    return options;
  }

  void _next() {
    if (!_controller.canContinueDetails) return;
    _controller.goNext();
  }

  @override
  Widget build(BuildContext context) {
    final isBusiness = _controller.isBusiness;
    return SignupStepLayout(
      title: isBusiness ? AuthSignupCopy.businessDetailsTitle : AuthSignupCopy.detailsTitle,
      subtitle: AuthSignupCopy.supporting,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isBusiness) ...[
              ZlTextField(
                label: AuthSignupCopy.businessNameLabel,
                placeholder: AuthSignupCopy.businessNamePlaceholder,
                controller: _businessName.controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.organizationName],
                onChanged: (value) => _controller.businessName.value = value,
                onSubmitted: (_) => _firstNameFocus.requestFocus(),
              ),
              const SizedBox(height: ZlSpace.field),
            ],
            ZlTextField(
              label: AuthSignupCopy.firstNameLabel,
              placeholder: AuthSignupCopy.firstNamePlaceholder,
              controller: _firstName.controller,
              focusNode: _firstNameFocus,
              autofocus: !isBusiness,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.givenName],
              onChanged: (value) => _controller.firstName.value = value,
              onSubmitted: (_) => (isBusiness ? _middleNameFocus : _lastNameFocus).requestFocus(),
            ),
            const SizedBox(height: ZlSpace.field),
            if (isBusiness) ...[
              ZlTextField(
                label: AuthSignupCopy.middleNameLabel,
                placeholder: AuthSignupCopy.middleNamePlaceholder,
                controller: _middleName.controller,
                focusNode: _middleNameFocus,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.middleName],
                onChanged: (value) => _controller.middleName.value = value,
                onSubmitted: (_) => _lastNameFocus.requestFocus(),
              ),
              const SizedBox(height: ZlSpace.field),
            ],
            ZlTextField(
              label: AuthSignupCopy.lastNameLabel,
              placeholder: AuthSignupCopy.lastNamePlaceholder,
              controller: _lastName.controller,
              focusNode: _lastNameFocus,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.familyName],
              onChanged: (value) => _controller.lastName.value = value,
              onSubmitted: (_) => _phoneFocus.requestFocus(),
            ),
            const SizedBox(height: ZlSpace.field),
            Obx(
              () => ZlPhoneField(
                label: AuthSignupCopy.phoneLabel,
                placeholder: AuthSignupCopy.phonePlaceholder,
                controller: _phone.controller,
                focusNode: _phoneFocus,
                country: _country,
                onDialTap: _pickDialCode,
                error: signupFieldText(_controller.phoneError),
                onChanged: _controller.setPhone,
                onSubmitted: (_) => _next(),
              ),
            ),
            if (isBusiness) ...[
              const SizedBox(height: ZlSpace.field),
              Obx(
                () => ZlSelectField(
                  label: AuthSignupCopy.interestLabel,
                  value: _controller.interest.value?.label,
                  placeholder: AuthSignupCopy.selectPlaceholder,
                  onTap: _pickInterest,
                ),
              ),
              const SizedBox(height: ZlSpace.field),
              Obx(
                () => ZlSelectField(
                  label: AuthSignupCopy.referralLabel,
                  value: _controller.referralSource.value?.label,
                  placeholder: AuthSignupCopy.selectPlaceholder,
                  onTap: _pickReferral,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
