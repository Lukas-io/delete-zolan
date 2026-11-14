import 'package:flutter/material.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/view/home/widgets/home_assets.dart';

Future<bool> showHomeVerifySheet(BuildContext context) async {
  final result = await showZlSheet<bool>(
    context,
    padding: const EdgeInsets.fromLTRB(ZlSpace.s4, ZlSpace.s8, ZlSpace.s4, ZlSpace.s4),
    builder: (sheetContext) => _VerifySheetBody(
      onVerify: () => Navigator.of(sheetContext).pop(true),
      onLater: () => Navigator.of(sheetContext).pop(false),
    ),
  );
  return result ?? false;
}

class _VerifySheetBody extends StatelessWidget {
  const _VerifySheetBody({required this.onVerify, required this.onLater});

  static const double artWidth = 120;
  static const double artHeight = 110;
  static const double bodyWidth = 233;

  final ZlTapCallback onVerify;
  final ZlTapCallback onLater;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Image.asset(HomeAssets.verifyAccount, width: artWidth, height: artHeight, fit: BoxFit.cover),
        ),
        const SizedBox(height: ZlSpace.s6),
        Text(HomeCopy.verifyTitle, textAlign: TextAlign.center, style: context.type.h5),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: bodyWidth),
            child: Text(
              HomeCopy.verifyBody,
              textAlign: TextAlign.center,
              style: context.type.bodyMedium.copyWith(color: c.inkMuted),
            ),
          ),
        ),
        const SizedBox(height: ZlSpace.s6),
        ZlButton(label: HomeCopy.verify, onPressed: onVerify),
        const SizedBox(height: ZlSpace.s4),
        ZlButton(label: HomeCopy.doThisLater, onPressed: onLater, variant: ZlButtonVariant.gray),
      ],
    );
  }
}
