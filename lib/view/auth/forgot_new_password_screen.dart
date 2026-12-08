import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/forgot_controller.dart';
import 'package:zolan/core/copy/auth_forgot_copy.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/auth/widgets/auth_scaffold.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';

class ForgotNewPasswordScreen extends StatefulWidget {
  const ForgotNewPasswordScreen({super.key});

  @override
  State<ForgotNewPasswordScreen> createState() => _ForgotNewPasswordScreenState();
}

class _ForgotNewPasswordScreenState extends State<ForgotNewPasswordScreen> {
  final ForgotController _controller = Get.find<ForgotController>();
  final FocusNode _confirmFocus = FocusNode();

  @override
  void dispose() {
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final isReset = await _controller.resetPassword();
    if (!mounted) return;
    if (isReset) {
      TextInput.finishAutofillContext();
      ZlNav.go(context, AuthRoutes.forgotSuccess);
      return;
    }
    final message = forgotFieldText(_controller.resetError.value);
    if (message != null) ZlToast.error(message);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: AuthForgotCopy.newPasswordTitle,
      subtitle: const Text(AuthForgotCopy.newPasswordSubtitle),
      bottom: Obx(
        () => ZlButton(
          label: Copy.continueLabel,
          isLoading: _controller.resetState.value == LoadState.loading,
          onPressed: _controller.canReset ? _submit : null,
        ),
      ),
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(
                () => ZlPasswordField(
                  label: AuthForgotCopy.newPasswordLabel,
                  placeholder: AuthForgotCopy.newPasswordPlaceholder,
                  error: _controller.showsPasswordTooShort ? AuthForgotCopy.passwordTooShort : null,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  autofocus: true,
                  onChanged: _controller.passwordChanged,
                  onSubmitted: (_) => _confirmFocus.requestFocus(),
                ),
              ),
              const SizedBox(height: ZlSpace.s3),
              Obx(
                () => ZlPasswordField(
                  label: AuthForgotCopy.confirmPasswordLabel,
                  placeholder: AuthForgotCopy.confirmPasswordPlaceholder,
                  focusNode: _confirmFocus,
                  error: _controller.showsMismatchError ? AuthForgotCopy.passwordMismatch : null,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: _controller.confirmPasswordChanged,
                  onSubmitted: (_) => _controller.canReset ? _submit() : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
