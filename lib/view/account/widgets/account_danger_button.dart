import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class AccountDangerButton extends StatelessWidget {
  const AccountDangerButton({super.key, required this.label, required this.onPressed, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  static const double disabledOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEnabled = onPressed != null && !isLoading;
    return Semantics(
      button: true,
      enabled: isEnabled,
      label: label,
      excludeSemantics: true,
      child: ZlPressable(
        onTap: isEnabled ? onPressed : null,
        child: AnimatedOpacity(
          duration: ZlMotion.of(context, ZlMotion.quick),
          curve: ZlMotion.fadeCurve,
          opacity: onPressed == null ? disabledOpacity : 1,
          child: Container(
            height: ZlSize.button,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.danger, borderRadius: BorderRadius.circular(ZlRadius.full)),
            child: isLoading
                ? ZlSpinner(color: c.onDanger, size: 20)
                : Text(label, style: context.type.bodyLgMedium.copyWith(color: c.onDanger)),
          ),
        ),
      ),
    );
  }
}
