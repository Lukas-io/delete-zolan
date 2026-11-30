import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/core/router/zl_nav.dart';

class SignupSuccessScreen extends StatefulWidget {
  const SignupSuccessScreen({super.key});

  @override
  State<SignupSuccessScreen> createState() => _SignupSuccessScreenState();
}

class _SignupSuccessScreenState extends State<SignupSuccessScreen> {
  static const String _artAsset = 'assets/images/auth/signup_pin_created.png';
  static const double _topInset = 61;

  final SignupController _controller = Get.find<SignupController>();

  @override
  void initState() {
    super.initState();
    ZlHaptics.success();
  }

  Future<void> _done() async {
    final isReady = await _controller.finish();
    if (!mounted) return;
    if (!isReady) {
      ZlToast.error(_controller.failure?.message ?? AuthSignupCopy.genericError);
      return;
    }
    ZlNav.go(context, HomeRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PopScope(
      canPop: false,
      child: ZlScaffold(
        appBar: const ZlAppBar(showsBack: false),
        bottom: Obx(
          () => ZlButton(
            label: Copy.done,
            isLoading: _controller.finishState.value == LoadState.loading,
            onPressed: _done,
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, _topInset, ZlSpace.gutter, 0),
          child: Column(
            children: [
              Image.asset(_artAsset, width: ZlSize.resultArt, height: ZlSize.resultArt),
              const SizedBox(height: ZlSpace.s6),
              Text(AuthSignupCopy.successTitle, textAlign: TextAlign.center, style: context.type.h4),
              const SizedBox(height: ZlSpace.s1),
              Text(
                AuthSignupCopy.successBody,
                textAlign: TextAlign.center,
                style: context.type.body.copyWith(color: c.inkMuted),
              ),
            ],
          ).zlEnter(context),
        ),
      ),
    );
  }
}
