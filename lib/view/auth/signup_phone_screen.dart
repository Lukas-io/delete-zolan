import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/view/auth/widgets/signup_country_sheet.dart';
import 'package:zolan/view/auth/widgets/signup_scaffold.dart';

class SignupPhoneScreen extends StatefulWidget {
  const SignupPhoneScreen({super.key});

  @override
  State<SignupPhoneScreen> createState() => _SignupPhoneScreenState();
}

class _SignupPhoneScreenState extends State<SignupPhoneScreen> {
  final SignupController _controller = Get.find<SignupController>();
  late final TextEditingController _firstName = TextEditingController(text: _controller.firstName.value);
  late final TextEditingController _lastName = TextEditingController(text: _controller.lastName.value);
  late final TextEditingController _phone = TextEditingController(text: _controller.phone.value);
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _phoneFocus.addListener(_touchOnBlur);
  }

  @override
  void dispose() {
    _phoneFocus.removeListener(_touchOnBlur);
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _lastNameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  void _touchOnBlur() {
    if (!_phoneFocus.hasFocus) _controller.touchPhone();
  }

  ZlDialCode get _dialCode {
    final dial = _controller.countryDialCode.value;
    return ZlDialCode.all.firstWhere((option) => option.dial == dial, orElse: () => ZlDialCode.nigeria);
  }

  Future<void> _pickDialCode() async {
    final picked = await showSignupDialSheet(context, selected: _dialCode);
    if (picked == null) return;
    _controller.countryDialCode.value = picked.dial;
  }

  void _next() {
    if (!_controller.canContinueDetails) return;
    context.push(AuthRoutes.signupPassword);
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      step: SignupStep.details,
      title: AuthSignupCopy.detailsTitle,
      subtitle: AuthSignupCopy.supporting,
      bottom: Obx(
        () => ZlButton(
          label: AuthSignupCopy.continueLabel,
          onPressed: _controller.canContinueDetails ? _next : null,
        ),
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZlTextField(
              label: AuthSignupCopy.firstNameLabel,
              placeholder: AuthSignupCopy.firstNamePlaceholder,
              controller: _firstName,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.givenName],
              onChanged: (value) => _controller.firstName.value = value,
              onSubmitted: (_) => _lastNameFocus.requestFocus(),
            ),
            const SizedBox(height: ZlSpace.field),
            ZlTextField(
              label: AuthSignupCopy.lastNameLabel,
              placeholder: AuthSignupCopy.lastNamePlaceholder,
              controller: _lastName,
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
                controller: _phone,
                focusNode: _phoneFocus,
                dialCode: _dialCode,
                onDialTap: _pickDialCode,
                error: _controller.phoneError,
                onChanged: _controller.setPhone,
                onSubmitted: (_) => _next(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
