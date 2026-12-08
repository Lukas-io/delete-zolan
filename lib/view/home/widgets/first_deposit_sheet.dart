import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/view/home/widgets/home_assets.dart';

Future<bool> showFirstDepositSheet(BuildContext context) async {
  final result = await showZlSheet<bool>(
    context,
    padding: EdgeInsets.zero,
    builder: (sheetContext) => _FirstDepositBody(onFund: () => Navigator.of(sheetContext).pop(true)),
  );
  return result ?? false;
}

class _FirstDepositBody extends StatelessWidget {
  const _FirstDepositBody({required this.onFund});

  static const double artHeight = 189;
  static const Color artBackground = Color(0xFFCACEFD);

  final VoidCallback onFund;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRect(
          child: Container(
            height: artHeight,
            color: artBackground,
            child: OverflowBox(
              maxHeight: double.infinity,
              child: Image.asset(HomeAssets.firstDeposit, fit: BoxFit.cover),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(ZlSpace.s4, ZlSpace.s6, ZlSpace.s4, ZlSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.strings.homeFirstDepositTitle, style: context.type.h5),
              const SizedBox(height: ZlSpace.s1),
              Text(context.strings.homeFirstDepositBody, style: context.type.bodyMedium.copyWith(color: c.inkMuted)),
              const SizedBox(height: ZlSpace.s6),
              ZlButton(label: context.strings.homeFundWallet, onPressed: onFund),
            ],
          ),
        ),
      ],
    );
  }
}
