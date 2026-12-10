import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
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
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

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
      title: context.strings.authSignupDialSheetTitle,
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
      title: context.strings.authSignupInterestLabel,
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
      title: context.strings.authSignupReferralLabel,
      options: options.referralSources,
      labelOf: (option) => option.label,
      selected: _controller.referralSource.value,
    );
    if (picked != null) _controller.referralSource.value = picked;
  }

  Future<BusinessSignupOptions?> _businessOptions() async {
    await _controller.loadBusinessOptions();
    final options = _controller.businessOptions.value;
    if (options == null) ZlToast.error(_controller.failure?.message ?? ZlL10n.strings.authSignupGenericError);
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
      title: isBusiness ? context.strings.authSignupBusinessDetailsTitle : context.strings.authSignupDetailsTitle,
      subtitle: context.strings.authSignupSupporting,
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isBusiness) ...[
                ZlTextField(
                  label: context.strings.authSignupBusinessNameLabel,
                  placeholder: context.strings.authSignupBusinessNamePlaceholder,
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
                label: context.strings.authSignupFirstNameLabel,
                placeholder: context.strings.authSignupFirstNamePlaceholder,
                controller: _firstName.controller,
                focusNode: _firstNameFocus,
                autofocus: !isBusiness,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.name,
                autofillHints: const [AutofillHints.givenName],
                onChanged: (value) => _controller.firstName.value = value,
                onSubmitted: (_) => (isBusiness ? _middleNameFocus : _lastNameFocus).requestFocus(),
              ),
              const SizedBox(height: ZlSpace.field),
              if (isBusiness) ...[
                ZlTextField(
                  label: context.strings.authSignupMiddleNameLabel,
                  placeholder: context.strings.authSignupMiddleNamePlaceholder,
                  controller: _middleName.controller,
                  focusNode: _middleNameFocus,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.name,
                  autofillHints: const [AutofillHints.middleName],
                  onChanged: (value) => _controller.middleName.value = value,
                  onSubmitted: (_) => _lastNameFocus.requestFocus(),
                ),
                const SizedBox(height: ZlSpace.field),
              ],
              ZlTextField(
                label: context.strings.authSignupLastNameLabel,
                placeholder: context.strings.authSignupLastNamePlaceholder,
                controller: _lastName.controller,
                focusNode: _lastNameFocus,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.name,
                autofillHints: const [AutofillHints.familyName],
                onChanged: (value) => _controller.lastName.value = value,
                onSubmitted: (_) => _phoneFocus.requestFocus(),
              ),
              const SizedBox(height: ZlSpace.field),
              Obx(
                () => ZlPhoneField(
                  label: context.strings.authSignupPhoneLabel,
                  placeholder: context.strings.authSignupPhonePlaceholder,
                  controller: _phone.controller,
                  focusNode: _phoneFocus,
                  country: _country,
                  onDialTap: _pickDialCode,
                  error: signupFieldText(context.strings, _controller.phoneError),
                  onChanged: _controller.setPhone,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _next(),
                ),
              ),
              if (isBusiness) ...[
                const SizedBox(height: ZlSpace.field),
                Obx(
                  () => ZlSelectField(
                    label: context.strings.authSignupInterestLabel,
                    value: _controller.interest.value?.label,
                    placeholder: context.strings.authSignupSelectPlaceholder,
                    onTap: _pickInterest,
                  ),
                ),
                const SizedBox(height: ZlSpace.field),
                Obx(
                  () => ZlSelectField(
                    label: context.strings.authSignupReferralLabel,
                    value: _controller.referralSource.value?.label,
                    placeholder: context.strings.authSignupSelectPlaceholder,
                    onTap: _pickReferral,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
