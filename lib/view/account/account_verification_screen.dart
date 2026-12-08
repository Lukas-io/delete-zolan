import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/kyc/kyc_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/view/kyc/widgets/kyc_level_card.dart';

class AccountVerificationScreen extends StatefulWidget {
  const AccountVerificationScreen({super.key});

  @override
  State<AccountVerificationScreen> createState() => _AccountVerificationScreenState();
}

class _AccountVerificationScreenState extends State<AccountVerificationScreen> {
  final KycController kyc = Get.find<KycController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => kyc.load());
  }

  Future<void> _open(BuildContext context, KycController kyc, KycLevel level) async {
    await context.push<bool>(HomeRoutes.kycLevelOf(level.kind));
    await kyc.load();
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountVerificationTitle),
      body: Obx(() {
        final levels = kyc.kyc.value.levels;
        return switch (kyc.state.value) {
          LoadState.failed => ZlStateCard(onAction: kyc.load),
          LoadState.loaded => ListView(
            padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s4),
            children: [
              for (var i = 0; i < levels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: ZlSpace.s4),
                  child: KycLevelCard(
                    level: levels[i],
                    onTap: levels[i].canStart ? () => _open(context, kyc, levels[i]) : null,
                  ),
                ).zlEnter(context, index: i),
            ],
          ),
          _ => const ZlContentSpinner(),
        };
      }),
    );
  }
}
