import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/view/auth/signup/signup_step_layout.dart';
import 'package:zolan/view/auth/widgets/signup_country_sheet.dart';

class SignupNationalityStep extends StatelessWidget {
  const SignupNationalityStep({super.key});

  SignupController get _controller => Get.find<SignupController>();

  ZlDialCode? get _selected {
    final name = _controller.country.value;
    if (name == null) return null;
    return ZlDialCode.all.firstWhere((option) => option.country == name, orElse: () => ZlDialCode.nigeria);
  }

  Future<void> _pickCountry(BuildContext context) async {
    final picked = await showSignupCountrySheet(context, selected: _selected);
    if (picked == null) return;
    _controller.selectCountry(picked.country, picked.dial);
  }

  @override
  Widget build(BuildContext context) {
    return SignupStepLayout(
      title: AuthSignupCopy.nationalityTitle,
      button: Obx(
        () => ZlButton(
          label: AuthSignupCopy.continueLabel,
          onPressed: _controller.canContinueNationality ? _controller.goNext : null,
        ),
      ),
      children: [
        Obx(() {
          final selected = _selected;
          return ZlSelectField(
            label: AuthSignupCopy.countryLabel,
            placeholder: AuthSignupCopy.countryPlaceholder,
            value: selected?.country,
            leading: selected == null ? null : ZlFlag(asset: selected.flagAsset),
            onTap: () => _pickCountry(context),
          );
        }),
      ],
    );
  }
}
