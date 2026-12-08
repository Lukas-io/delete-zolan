import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/account/kyc_flow_controller.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/kyc/kyc_form.dart';

Future<void> showKycOptionSheet(BuildContext context, KycFlowController flow, KycField field) {
  return showZlSheet<void>(
    context,
    title: field.sheetTitle,
    padding: const EdgeInsets.fromLTRB(ZlSpace.s4, 0, ZlSpace.s4, ZlSpace.s2),
    builder: (sheetContext) => _OptionList(flow: flow, field: field, close: () => Navigator.of(sheetContext).pop()),
  );
}

class _OptionList extends StatelessWidget {
  const _OptionList({required this.flow, required this.field, required this.close});

  final KycFlowController flow;
  final KycField field;
  final VoidCallback close;

  bool get _isMulti => field.kind == KycFieldKind.multi;

  void _tap(BuildContext context, String option) {
    ZlHaptics.selectionChanged();
    if (_isMulti) {
      flow.toggle(field.id, option);
      return;
    }
    flow.setText(field.id, option);
    Future<void>.delayed(ZlMotion.of(context, ZlMotion.choiceHold), () {
      if (context.mounted) close();
    });
  }

  bool _isChecked(String option) => _isMulti ? flow.listOf(field.id).contains(option) : flow.textOf(field.id) == option;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in field.options)
            ZlPressable.row(
              onTap: () => _tap(context, option.label),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: ZlSize.field + ZlSpace.s4),
                child: Row(
                  children: [
                    if (option.flagAsset != null) ...[
                      ZlFlag(asset: option.flagAsset!, size: ZlSize.flagRow),
                      const SizedBox(width: ZlSpace.s3),
                    ],
                    Expanded(child: Text(option.label, style: context.type.bodyMedium)),
                    const SizedBox(width: ZlSpace.s3),
                    IgnorePointer(
                      child: ZlCheckbox(isChecked: _isChecked(option.label), isSquare: _isMulti),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
