import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlActionButton extends StatelessWidget {
  const ZlActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
    this.isDimmed = false,
  });

  final ZlIcons icon;
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;
  final bool isDimmed;

  static const double disabledOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: ZlPressable(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: ZlMotion.of(context, ZlMotion.quick),
          curve: ZlMotion.fadeCurve,
          opacity: onTap == null || isDimmed ? disabledOpacity : 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: ZlSize.actionCircle,
                height: ZlSize.actionCircle,
                decoration: BoxDecoration(color: isPrimary ? c.brand : c.fill, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: ZlIcon(icon, color: isPrimary ? c.onBrand : c.ink),
              ),
              const SizedBox(height: ZlSpace.s2h),
              Text(label, style: context.type.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
