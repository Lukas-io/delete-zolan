import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

const String _verifiedArt = 'assets/images/business/kyb_verified.png';

Future<void> showKybVerifiedSheet(BuildContext context) {
  ZlHaptics.success();
  return showZlSheet<void>(
    context,
    padding: const EdgeInsets.fromLTRB(ZlSpace.s4, ZlSpace.s8, ZlSpace.s4, ZlSpace.s4),
    builder: (sheetContext) => _KybVerifiedBody(onDone: () => Navigator.of(sheetContext).pop()),
  );
}

class _KybVerifiedBody extends StatelessWidget {
  const _KybVerifiedBody({required this.onDone});

  static const double _artSize = 100;

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Image.asset(_verifiedArt, width: _artSize, height: _artSize),
        ),
        const SizedBox(height: ZlSpace.s5),
        Text(context.strings.kybVerifiedTitle, textAlign: TextAlign.center, style: context.type.h5),
        Text(
          context.strings.kybVerifiedBody,
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: context.colors.inkMuted),
        ),
        const SizedBox(height: ZlSpace.s6),
        ZlButton(label: context.strings.kybDone, onPressed: onDone),
      ],
    );
  }
}
