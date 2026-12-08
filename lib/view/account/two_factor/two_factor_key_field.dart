import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_copy_action.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';

class TwoFactorKeyField extends StatelessWidget {
  const TwoFactorKeyField({super.key, required this.secret});

  final String secret;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlFieldFrame(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: SelectableText(secret, maxLines: 1, style: context.type.body.copyWith(color: c.ink)),
            ),
          ),
          const SizedBox(width: 12),
          ZlCopyIconButton(value: secret, semanticLabel: context.strings.twoFactorCopyKey),
        ],
      ),
    );
  }
}
