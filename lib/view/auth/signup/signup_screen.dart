import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_step_pager.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/theme/zl_insets.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_keypad.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/design/widgets/zl_progress_bar.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/view/auth/signup/signup_details_step.dart';
import 'package:zolan/view/auth/signup/signup_edge_back.dart';
import 'package:zolan/view/auth/signup/signup_email_step.dart';
import 'package:zolan/view/auth/signup/signup_nationality_step.dart';
import 'package:zolan/view/auth/signup/signup_otp_step.dart';
import 'package:zolan/view/auth/signup/signup_password_step.dart';
import 'package:zolan/view/auth/signup/signup_pin_confirm_step.dart';
import 'package:zolan/view/auth/signup/signup_pin_step.dart';
import 'package:zolan/view/auth/signup/signup_step_actions.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final SignupController _controller = Get.find<SignupController>();
  final SignupStepActions _actions = SignupStepActions();
  final GlobalKey<ZlPinScaffoldState> _pinPad = GlobalKey<ZlPinScaffoldState>();
  final GlobalKey<ZlPinScaffoldState> _confirmPad = GlobalKey<ZlPinScaffoldState>();
  final ValueNotifier<bool> _isFocusOpen = ValueNotifier<bool>(true);
  late final Worker _stepWatch;
  SignupStep _shown = SignupStep.nationality;

  @override
  void initState() {
    super.initState();
    _controller.reset();
    _stepWatch = ever<SignupStep>(_controller.step, _onStep);
  }

  @override
  void dispose() {
    _stepWatch.dispose();
    _isFocusOpen.dispose();
    super.dispose();
  }

  void _onStep(SignupStep next) {
    _isFocusOpen.value = _shown.usesKeyboard && next.usesKeyboard;
    if (!next.usesKeyboard) FocusManager.instance.primaryFocus?.unfocus();
    _shown = next;
  }

  void _onSettled() => _isFocusOpen.value = true;

  void _back() {
    if (!_controller.isFirstStep) {
      _controller.goBack();
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      ZlNav.go(context, AuthRoutes.login);
    }
  }

  bool get _hasEdgeBack => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final step = _controller.step.value;
      final isFirst = _controller.isFirstStep;
      return PopScope(
        canPop: isFirst,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: ZlFocusGate(
          isOpen: _isFocusOpen,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ZlScaffold(
                appBar: ZlAppBar(
                  onBack: _back,
                  bottom: ZlProgressBar(value: step.progress),
                ),
                body: SignupActionScope(
                  actions: _actions,
                  child: Column(
                    children: [
                      Expanded(
                        child: ZlStepPager(
                          turn: ZlPageTurn.step,
                          index: step.index,
                          onSettled: _onSettled,
                          child: KeyedSubtree(key: ValueKey(step), child: _step(step)),
                        ),
                      ),
                      _continueBar(),
                      _keypadBar(),
                    ],
                  ),
                ),
              ),
              if (_hasEdgeBack && !isFirst) SignupEdgeBack(onBack: _back),
            ],
          ),
        ),
      );
    });
  }

  Widget _continueBar() {
    return Obx(() {
      final step = _controller.step.value;
      return ZlReveal(
        isVisible: step.hasContinue,
        child: Padding(
          padding: EdgeInsets.fromLTRB(ZlSpace.s4, ZlSpace.s4, ZlSpace.s4, ZlInsets.actionBottom(context)),
          child: ZlButton(
            label: AuthSignupCopy.continueLabel,
            isLoading: _controller.isContinueLoading(step),
            onPressed: _controller.canContinue(step) ? () => _actions.run(step) : null,
          ),
        ),
      );
    });
  }

  ZlPinScaffoldState? get _activePad => switch (_controller.step.value) {
    SignupStep.pin => _pinPad.currentState,
    SignupStep.pinConfirm => _confirmPad.currentState,
    _ => null,
  };

  Widget _keypadBar() {
    return Obx(
      () => ZlReveal(
        isVisible: _controller.step.value.usesPinPad,
        child: Padding(
          padding: EdgeInsets.only(top: ZlSpace.s4, bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s6),
          child: ZlKeypad(onDigit: (digit) => _activePad?.enterDigit(digit), onDelete: () => _activePad?.deleteDigit()),
        ),
      ),
    );
  }

  Widget _step(SignupStep step) {
    return switch (step) {
      SignupStep.nationality => const SignupNationalityStep(),
      SignupStep.email => const SignupEmailStep(),
      SignupStep.otp => const SignupOtpStep(),
      SignupStep.details => const SignupDetailsStep(),
      SignupStep.password => const SignupPasswordStep(),
      SignupStep.pin => SignupPinStep(pad: _pinPad),
      SignupStep.pinConfirm => SignupPinConfirmStep(pad: _confirmPad),
    };
  }
}
