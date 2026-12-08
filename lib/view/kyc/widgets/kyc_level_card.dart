import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/view/kyc/widgets/kyc_level_view.dart';

class KycLevelCard extends StatelessWidget {
  const KycLevelCard({super.key, required this.level, this.onTap});

  final KycLevel level;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = Container(
      padding: const EdgeInsets.all(ZlSpace.s4),
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(ZlRadius.card),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ZlIcon(level.kind.icon, color: c.brand),
              ZlSwap(value: level.status, alignment: Alignment.centerRight, child: level.badge(context)),
            ],
          ),
          const SizedBox(height: ZlSpace.s3),
          Text(level.kind.title(context), style: context.type.bodyMedium),
          Text(level.subtitle(context), style: context.type.body.copyWith(color: c.inkSubtle)),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      label: '${level.kind.title(context)}. ${level.subtitle(context)}',
      excludeSemantics: onTap != null,
      child: onTap == null ? card : ZlPressable(onTap: onTap, pressedScale: 0.98, child: card),
    );
  }
}
