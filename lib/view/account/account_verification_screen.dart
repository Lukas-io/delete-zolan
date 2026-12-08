import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/home/kyc_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/zl_flow_scope.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/view/home/widgets/kyc_level_view.dart';

class AccountVerificationScreen extends StatelessWidget {
  const AccountVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ZlFlowScope<KycController>(
      create: () => KycController(Get.find<UserRepository>(), Get.find<SessionController>()),
      child: const _VerificationBody(),
    );
  }
}

class _VerificationBody extends StatelessWidget {
  const _VerificationBody();

  Future<void> _open(BuildContext context, KycController kyc, KycLevel level) async {
    await context.push<bool>(HomeRoutes.kycLevelOf(level.kind));
    await kyc.load();
  }

  @override
  Widget build(BuildContext context) {
    final kyc = Get.find<KycController>();
    final c = context.colors;
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.verificationTitle),
      body: Obx(() {
        final levels = kyc.kyc.value.levels;
        return switch (kyc.state.value) {
          LoadState.failed => ZlStateCard(onAction: kyc.load),
          LoadState.loaded => ListView(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            children: [
              for (var i = 0; i < levels.length; i++)
                ZlListRow(
                  leading: ZlIcon(levels[i].kind.icon, color: c.brand),
                  title: levels[i].kind.title,
                  subtitle: levels[i].subtitle,
                  subtitleMaxLines: 2,
                  isTitleMedium: true,
                  showsDivider: i < levels.length - 1,
                  trailing: levels[i].badge,
                  onTap: levels[i].canStart ? () => _open(context, kyc, levels[i]) : null,
                ).zlEnter(context, index: i),
            ],
          ),
          _ => const ZlContentSpinner(),
        };
      }),
    );
  }
}
