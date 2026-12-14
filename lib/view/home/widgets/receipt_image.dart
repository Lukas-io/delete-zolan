import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_receipt_labels.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/model/transaction/transaction.dart';

class ReceiptImage extends StatelessWidget {
  const ReceiptImage({super.key, required this.record});

  static const String logoAsset = 'assets/images/brand/zolan_logo_white.png';
  static const double width = 462;
  static const double _inset = 28;
  static const double _logoHeight = 24;
  static const double _cardRadius = 20;

  final TransactionRecord record;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = context.strings.receiptRowsOf(record);
    return SizedBox(
      width: width,
      child: ColoredBox(
        color: c.brand,
        child: Padding(
          padding: const EdgeInsets.all(_inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Image.asset(logoAsset, height: _logoHeight),
                  const Spacer(),
                  Text(context.strings.receiptImageTitle, style: context.type.bodyMedium.copyWith(color: c.onBrand)),
                ],
              ),
              const SizedBox(height: ZlSpace.s6),
              DecoratedBox(
                decoration: BoxDecoration(color: c.surface0, borderRadius: BorderRadius.circular(_cardRadius)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s6),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s8),
                        child: Text(ZlFormat.money(record.amount), style: context.type.h2),
                      ),
                      for (var i = 0; i < rows.length; i++)
                        ZlDetailRow(label: rows[i].$1, value: rows[i].$2, showsDivider: i < rows.length - 1),
                      const SizedBox(height: ZlSpace.s2),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: ZlSpace.s6),
              Text(
                context.strings.receiptImageFooter('${DateTime.now().year}'),
                textAlign: TextAlign.center,
                style: context.type.caption.copyWith(color: c.onBrand),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
