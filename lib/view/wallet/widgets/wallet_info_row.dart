import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_copy_action.dart';

class WalletInfoRow extends StatelessWidget {
  const WalletInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.isCopyable = false,
    this.showsDivider = true,
  });

  final String label;
  final String value;
  final bool isCopyable;
  final bool showsDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.type.body.copyWith(color: c.inkSubtle)),
                  const SizedBox(height: ZlSpace.s1 / 2),
                  Text(value, style: context.type.bodyLgBold),
                ],
              ),
            ),
            if (isCopyable) ...[
              const SizedBox(width: ZlSpace.s3),
              ZlCopyIconButton(value: value, semanticLabel: label),
            ],
          ],
        ),
      ),
    );
  }
}
