import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pickers.dart';
import 'package:zolan/model/common/zl_country.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/view/auth/signup/signup_step_actions.dart';
import 'package:zolan/view/auth/signup/signup_step_layout.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class SignupNationalityStep extends StatefulWidget {
  const SignupNationalityStep({super.key});

  @override
  State<SignupNationalityStep> createState() => _SignupNationalityStepState();
}

class _SignupNationalityStepState extends State<SignupNationalityStep> with SignupStepAction<SignupNationalityStep> {
  final SignupController _controller = Get.find<SignupController>();

  @override
  SignupStep get actionStep => SignupStep.nationality;

  @override
  ZlTapCallback get action => _controller.goNext;

  ZlCountry? get _selected {
    final name = _controller.country.value;
    return name == null ? null : ZlCountries.to.byCountry(name);
  }

  Future<void> _pickCountry() async {
    final picked = await showZlCountrySheet(
      context,
      title: context.strings.authSignupCountrySheetTitle,
      selected: _selected,
    );
    if (picked == null) return;
    _controller.selectCountry(picked.name, picked.dial);
  }

  @override
  Widget build(BuildContext context) {
    return SignupStepLayout(
      title: context.strings.authSignupNationalityTitle,
      children: [
        Obx(() {
          final selected = _selected;
          return ZlSelectField(
            label: context.strings.authSignupCountryLabel,
            placeholder: context.strings.authSignupCountryPlaceholder,
            value: selected?.name,
            leading: selected == null ? null : ZlFlag(asset: selected.flagAsset),
            onTap: _pickCountry,
          );
        }),
      ],
    );
  }
}
