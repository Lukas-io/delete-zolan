import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/services/zl_push.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/load_state.dart';

class SignupNotificationsScreen extends StatefulWidget {
  const SignupNotificationsScreen({super.key});

  @override
  State<SignupNotificationsScreen> createState() => _SignupNotificationsScreenState();
}

class _SignupNotificationsScreenState extends State<SignupNotificationsScreen> {
  static const String _artAsset = 'assets/images/auth/signup_notifications.png';

  final SignupController _controller = Get.find<SignupController>();
  bool _isAsking = false;

  Future<void> _enable() async {
    setState(() => _isAsking = true);
    await Get.find<ZlPush>().requestPermission();
    if (!mounted) return;
    setState(() => _isAsking = false);
    await _showAccountCreated();
  }

  Future<void> _showAccountCreated() async {
    await showZlSheet<void>(
      context,
      hasClose: false,
      isDismissible: false,
      padding: const EdgeInsets.fromLTRB(ZlSpace.s4, ZlSpace.s6, ZlSpace.s4, ZlSpace.s8),
      builder: (sheetContext) => _AccountCreatedBody(onContinue: () => _enterHome(sheetContext)),
    );
  }

  Future<void> _enterHome(BuildContext sheetContext) async {
    final isReady = await _controller.finish();
    if (!mounted) return;
    if (!isReady) {
      ZlToast.error(_controller.failure?.message ?? context.strings.authSignupGenericError);
      return;
    }
    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
    ZlNav.go(context, HomeRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ZlScaffold(
        appBar: const ZlAppBar(showsBack: false),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZlButton(label: context.strings.authSignupNotificationsEnable, isLoading: _isAsking, onPressed: _enable),
            const SizedBox(height: ZlSpace.s4),
            ZlButton(
              label: context.strings.authSignupNotificationsSkip,
              variant: ZlButtonVariant.gray,
              onPressed: _isAsking ? null : _showAccountCreated,
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(_artAsset, width: ZlSize.promptArt, height: ZlSize.promptArt),
                const SizedBox(height: ZlSpace.s6),
                Text(context.strings.authSignupNotificationsTitle, textAlign: TextAlign.center, style: context.type.h4),
                const SizedBox(height: ZlSpace.s1),
                Text(
                  context.strings.authSignupNotificationsBody,
                  textAlign: TextAlign.center,
                  style: context.type.body.copyWith(color: context.colors.inkMuted),
                ),
              ],
            ).zlEnter(context),
          ),
        ),
      ),
    );
  }
}

class _AccountCreatedBody extends StatelessWidget {
  const _AccountCreatedBody({required this.onContinue});

  static const String _artAsset = 'assets/images/auth/signup_account_created.png';

  final Future<void> Function() onContinue;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SignupController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Image.asset(_artAsset, width: ZlSize.promptArt, height: ZlSize.promptArt),
        const SizedBox(height: ZlSpace.s6),
        Text(context.strings.authSignupAccountCreatedTitle, textAlign: TextAlign.center, style: context.type.h5),
        const SizedBox(height: ZlSpace.s1),
        Text(
          context.strings.authSignupAccountCreatedBody,
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: context.colors.inkMuted),
        ),
        const SizedBox(height: ZlSpace.s6),
        Obx(
          () => ZlButton(
            label: context.strings.authSignupStartExploring,
            isLoading: controller.finishState.value == LoadState.loading,
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }
}
