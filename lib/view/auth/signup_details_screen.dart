import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/model/auth/signup_countries.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/view/auth/widgets/signup_country_sheet.dart';
import 'package:zolan/view/auth/widgets/signup_scaffold.dart';

class SignupDetailsScreen extends StatefulWidget {
  const SignupDetailsScreen({super.key});

  @override
  State<SignupDetailsScreen> createState() => _SignupDetailsScreenState();
}

class _SignupDetailsScreenState extends State<SignupDetailsScreen> {
  final SignupController _controller = Get.find<SignupController>();

  @override
  void initState() {
    super.initState();
    _controller.reset();
  }

  ZlDialCode? get _selected {
    final name = _controller.country.value;
    if (name == null) return null;
    return SignupCountries.all.firstWhere((option) => option.country == name, orElse: () => SignupCountries.nigeria);
  }

  Future<void> _pickCountry() async {
    final picked = await showSignupCountrySheet(context, selected: _selected);
    if (picked == null) return;
    _controller.selectCountry(picked.country, picked.dial);
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      step: SignupStep.nationality,
      title: AuthSignupCopy.nationalityTitle,
      bottom: Obx(
        () => ZlButton(
          label: AuthSignupCopy.continueLabel,
          onPressed: _controller.canContinueNationality ? () => context.push(AuthRoutes.signupEmail) : null,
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
            onTap: _pickCountry,
          );
        }),
      ],
    );
  }
}
