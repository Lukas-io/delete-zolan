import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/home/kyc_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/kyc_copy.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/zl_flow_scope.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/view/home/widgets/kyc_level_view.dart';

Future<void> showKycSheet(BuildContext context) async {
  final next = await showZlSheet<KycLevelKind>(
    context,
    hasClose: false,
    padding: const EdgeInsets.fromLTRB(ZlSpace.s4, ZlSpace.s6, ZlSpace.s4, ZlSpace.s4),
    builder: (sheetContext) => ZlFlowScope<KycController>(
      create: () => KycController(Get.find<UserRepository>(), Get.find<SessionController>()),
      child: _KycSheetBody(onContinue: (kind) => Navigator.of(sheetContext).pop(kind)),
    ),
  );
  if (next != null && context.mounted) await context.push<bool>(HomeRoutes.kycLevelOf(next));
}

class _KycSheetBody extends StatelessWidget {
  const _KycSheetBody({required this.onContinue});

  static const double loadingHeight = 160;

  final ValueChanged<KycLevelKind?> onContinue;

  @override
  Widget build(BuildContext context) {
    final kyc = Get.find<KycController>();
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(KycCopy.sheetTitle, textAlign: TextAlign.center, style: context.type.h5),
        const SizedBox(height: ZlSpace.s2),
        Text(
          KycCopy.sheetBody,
          textAlign: TextAlign.center,
          style: context.type.bodyMedium.copyWith(color: c.inkMuted),
        ),
        const SizedBox(height: ZlSpace.s4),
        Obx(() {
          final state = kyc.state.value;
          if (state == LoadState.failed) return ZlStateCard(onAction: kyc.load);
          if (state != LoadState.loaded) {
            return SizedBox(height: loadingHeight, child: Center(child: ZlSpinner(color: c.inkSubtle)));
          }
          final levels = kyc.kyc.value.levels;
          return Column(
            children: [
              for (var i = 0; i < levels.length; i++)
                ZlListRow(
                  leading: ZlIcon(levels[i].kind.icon, color: c.brand),
                  title: levels[i].kind.title,
                  subtitle: levels[i].kind.body,
                  subtitleMaxLines: 2,
                  isTitleMedium: true,
                  showsChevron: false,
                  showsDivider: true,
                ),
              const SizedBox(height: ZlSpace.s4),
              ZlButton(
                label: kyc.kyc.value.nextLevel == null ? Copy.done : KycCopy.continueLabel,
                onPressed: () => onContinue(kyc.kyc.value.nextLevel?.kind),
              ),
            ],
          );
        }),
      ],
    );
  }
}
