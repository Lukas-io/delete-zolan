import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/two_factor_controller.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class TwoFactorIntroScreen extends StatelessWidget {
  const TwoFactorIntroScreen({super.key});

  static const String _artAsset = 'assets/images/account/two_factor_shield.png';
  static const double _artSize = 194;

  Future<void> _activate(BuildContext context, TwoFactorController controller) async {
    await controller.startSetup();
    if (!context.mounted || controller.setupState.value != LoadState.loaded) return;
    await context.push(AccountRoutes.twoFactorScan);
  }

  Future<void> _deactivate(BuildContext context, TwoFactorController controller) async {
    final isConfirmed = await showZlConfirmSheet(
      context,
      title: context.strings.twoFactorDeactivateTitle,
      body: context.strings.twoFactorDeactivateBody,
      confirmLabel: context.strings.twoFactorDeactivate,
      isDestructive: true,
    );
    if (!isConfirmed || !context.mounted) return;
    final isDeactivated = await controller.deactivate();
    if (!isDeactivated || !context.mounted) return;
    ZlHaptics.success();
    ZlToast.success(context.strings.twoFactorDeactivated);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TwoFactorController>();
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.twoFactorTitle),
      bottom: Obx(
        () => controller.isEnabled
            ? ZlButton(
                label: context.strings.twoFactorDeactivate,
                isLoading: controller.isDeactivating.value,
                onPressed: () => _deactivate(context, controller),
              )
            : ZlButton(
                label: context.strings.twoFactorActivate,
                isLoading: controller.setupState.value == LoadState.loading,
                onPressed: () => _activate(context, controller),
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          Center(
            child: Image.asset(_artAsset, width: _artSize, height: _artSize),
          ).zlEnter(context),
          const SizedBox(height: ZlSpace.s6),
          AccountMenuRow(
            icon: ZlIcons.user,
            title: context.strings.twoFactorDownloadTitle,
            subtitle: context.strings.twoFactorDownloadBody,
            showsDivider: false,
            showsChevron: false,
          ).zlEnter(context, index: 1),
          AccountMenuRow(
            icon: ZlIcons.lock,
            title: context.strings.twoFactorEnterTitle,
            subtitle: context.strings.twoFactorEnterBody,
            showsDivider: false,
            showsChevron: false,
          ).zlEnter(context, index: 2),
        ],
      ),
    );
  }
}
