import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/login_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/view/auth/widgets/account_entry_sheet.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_insets.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_link_text.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/view/auth/widgets/login_header.dart';
import 'package:zolan/view/auth/widgets/sign_in_completion.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginController _controller = Get.find<LoginController>();
  late final ZlRxText _identifier = ZlRxText(_controller.identifier);
  late final ZlRxText _password = ZlRxText(_controller.password);
  final FocusNode _passwordFocus = FocusNode();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final outcome = await _controller.submit();
    if (!mounted) return;
    switch (outcome) {
      case LoginOutcome.failed:
        return;
      case LoginOutcome.needsCode:
        context.push(AuthRoutes.loginCode);
      case LoginOutcome.signedIn:
        await completeSignIn(context, _controller);
    }
  }

  Future<void> _createAccount() async {
    final isEmail = await showAccountEntrySheet(context, AccountEntryKind.createAccount);
    if (!isEmail || !mounted) return;
    Get.find<SessionController>().accountType.value = null;
    context.push(AuthRoutes.accountType);
  }

  void _dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goBack();
      },
      child: _scaffold(),
    );
  }

  // TODO(design): N15 the design draws a support chat icon top right, signed out users cannot reach support yet
  Widget _scaffold() {
    return ZlScaffold(
      appBar: ZlAppBar(onBack: _goBack),
      bottom: _bottom(),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _dismissKeyboard,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LoginHeader(title: context.strings.authLoginTitle, subtitle: context.strings.authLoginSubtitle),
              const SizedBox(height: ZlSpace.s6),
              _form().zlEnter(context, index: 2),
              const SizedBox(height: ZlSpace.s4),
              Center(
                child: ZlTextLink(
                  label: context.strings.authLoginForgotPassword,
                  onTap: () => context.push(AuthRoutes.forgotEmail),
                ),
              ).zlEnter(context, index: 3),
            ],
          ),
        ),
      ),
    );
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      ZlNav.go(context, AuthRoutes.onboarding);
    }
  }

  Widget _form() {
    return Obx(
      () => AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZlTextField(
              label: context.strings.authLoginIdentifierLabel,
              placeholder: context.strings.authLoginIdentifierPlaceholder,
              controller: _identifier.controller,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username, AutofillHints.email],
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
              enabled: !_controller.isLoggingIn,
              onChanged: _controller.setIdentifier,
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: ZlSpace.field),
            ZlPasswordField(
              controller: _password.controller,
              focusNode: _passwordFocus,
              error: loginFieldText(context.strings, _controller.loginError.value),
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onChanged: _controller.setPassword,
              onSubmitted: (_) {
                if (_controller.canSubmit) _submit();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottom() {
    final isKeyboardUp = ZlInsets.hasKeyboard(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: ZlMotion.of(context, ZlMotion.quick),
          curve: ZlMotion.fadeCurve,
          alignment: Alignment.bottomCenter,
          child: isKeyboardUp
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: ZlSpace.s6),
                  child: ZlLinkText(
                    text: context.strings.authLoginNewUserPrompt,
                    link: context.strings.authLoginCreateAccount,
                    onTap: _createAccount,
                  ),
                ),
        ),
        Obx(
          () => ZlButton(
            label: context.strings.authLoginLogIn,
            isLoading: _controller.isLoggingIn,
            onPressed: _controller.canSubmit ? _submit : null,
          ),
        ),
      ],
    );
  }
}
