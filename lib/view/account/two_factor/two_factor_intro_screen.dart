import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/two_factor_controller.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/core/copy/two_factor_copy.dart';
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
      title: TwoFactorCopy.deactivateTitle,
      body: TwoFactorCopy.deactivateBody,
      confirmLabel: TwoFactorCopy.deactivate,
      isDestructive: true,
    );
    if (!isConfirmed || !context.mounted) return;
    final isDeactivated = await controller.deactivate();
    if (!isDeactivated || !context.mounted) return;
    ZlHaptics.success();
    ZlToast.success(TwoFactorCopy.deactivated);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TwoFactorController>();
    return ZlScaffold(
      appBar: const ZlAppBar(title: TwoFactorCopy.title),
      bottom: Obx(
        () => controller.isEnabled
            ? ZlButton(
                label: TwoFactorCopy.deactivate,
                isLoading: controller.isDeactivating.value,
                onPressed: () => _deactivate(context, controller),
              )
            : ZlButton(
                label: TwoFactorCopy.activate,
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
          const AccountMenuRow(
            icon: ZlIcons.user,
            title: TwoFactorCopy.downloadTitle,
            subtitle: TwoFactorCopy.downloadBody,
            showsDivider: false,
            showsChevron: false,
          ).zlEnter(context, index: 1),
          const AccountMenuRow(
            icon: ZlIcons.lock,
            title: TwoFactorCopy.enterTitle,
            subtitle: TwoFactorCopy.enterBody,
            showsDivider: false,
            showsChevron: false,
          ).zlEnter(context, index: 2),
        ],
      ),
    );
  }
}
