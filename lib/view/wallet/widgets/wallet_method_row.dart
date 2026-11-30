import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class WalletMethodRow extends StatelessWidget {
  const WalletMethodRow({super.key, required this.icon, required this.label, required this.onTap});

  final ZlIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ZlPressable.row(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
        child: Row(
          children: [
            ZlIcon(icon, color: context.colors.brand),
            const SizedBox(width: ZlSpace.s3),
            Expanded(child: Text(label, style: context.type.bodyBold)),
          ],
        ),
      ),
    );
  }
}
