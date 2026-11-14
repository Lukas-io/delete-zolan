import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_switch.dart';

class PaymentToggleRow extends StatelessWidget {
  const PaymentToggleRow({
    super.key,
    required this.label,
    required this.isOn,
    required this.onChanged,
  });

  final String label;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ZlPressable.text(
      onTap: () => onChanged(!isOn),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s2),
        child: Row(
          children: [
            Expanded(child: Text(label, style: context.type.bodyMedium)),
            ZlSwitch(label: label, isOn: isOn, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
