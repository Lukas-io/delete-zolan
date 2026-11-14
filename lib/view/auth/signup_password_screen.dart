import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/auth/signup_password_rule.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/auth/widgets/signup_password_rules.dart';
import 'package:zolan/view/auth/widgets/signup_scaffold.dart';

class SignupPasswordScreen extends StatefulWidget {
  const SignupPasswordScreen({super.key});

  @override
  State<SignupPasswordScreen> createState() => _SignupPasswordScreenState();
}

class _SignupPasswordScreenState extends State<SignupPasswordScreen> {
  static const int stepsBackToEmail = 3;

  final SignupController _controller = Get.find<SignupController>();
  late final TextEditingController _password = TextEditingController(text: _controller.password.value);
  late final TextEditingController _confirm = TextEditingController(text: _controller.confirmPassword.value);
  final FocusNode _confirmFocus = FocusNode();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_controller.canContinuePassword) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final router = GoRouter.of(context);
    final isCreated = await _controller.createAccount();
    if (!mounted) return;
    if (isCreated) {
      TextInput.finishAutofillContext();
      await router.push(AuthRoutes.signupPin);
      return;
    }
    ZlToast.error(_controller.failureMessage ?? AuthSignupCopy.genericError);
    for (var i = 0; i < stepsBackToEmail && router.canPop(); i++) {
      router.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      step: SignupStep.password,
      title: AuthSignupCopy.passwordTitle,
      subtitle: AuthSignupCopy.supporting,
      bottom: Obx(
        () => ZlButton(
          label: AuthSignupCopy.continueLabel,
          isLoading: _controller.signUpState.value == LoadState.loading,
          onPressed: _controller.canContinuePassword ? _submit : null,
        ),
      ),
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZlPasswordField(
                label: AuthSignupCopy.passwordLabel,
                placeholder: AuthSignupCopy.passwordPlaceholder,
                controller: _password,
                autofocus: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (value) => _controller.password.value = value,
                onSubmitted: (_) => _confirmFocus.requestFocus(),
              ),
              const SizedBox(height: ZlSpace.field),
              Obx(
                () => ZlPasswordField(
                  label: AuthSignupCopy.confirmPasswordLabel,
                  placeholder: AuthSignupCopy.confirmPasswordPlaceholder,
                  controller: _confirm,
                  focusNode: _confirmFocus,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  error: _controller.confirmPasswordError,
                  onChanged: (value) => _controller.confirmPassword.value = value,
                  onSubmitted: (_) => _submit(),
                ),
              ),
            ],
          ),
        ),
        Obx(() {
          final met = {
            for (final rule in SignupPasswordRule.values)
              if (_controller.isRuleMet(rule)) rule,
          };
          return SignupPasswordRules(metRules: met);
        }),
      ],
    );
  }
}
