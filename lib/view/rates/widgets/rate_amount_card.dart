import 'package:flutter/material.dart';
import 'package:zolan/design/widgets/zl_amount_fit.dart';
import 'package:zolan/core/copy/rates_copy.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_focus_area.dart';
import 'package:zolan/model/common/currency.dart';

class RateAmountCard extends StatelessWidget {
  const RateAmountCard({
    super.key,
    required this.currency,
    required this.onPickCurrency,
    this.controller,
    this.onChanged,
    this.readOnlyText,
  });

  final Currency currency;
  final VoidCallback onPickCurrency;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? readOnlyText;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = context.type.h2;
    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: 14),
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(ZlRadius.md),
        border: Border.all(color: c.control),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(RatesCopy.amountToSend, style: context.type.bodyMedium.copyWith(color: c.inkMuted)),
                const SizedBox(height: ZlSpace.s1),
                if (readOnlyText != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ZlRoll(text: readOnlyText!, style: style),
                  )
                else
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller!,
                    builder: (context, typed, _) => ZlAmountFit(
                      text: '${currency.symbol}${typed.text.isEmpty ? '0' : typed.text}',
                      style: style,
                      builder: (fitted) => Row(
                        children: [
                          Text(currency.symbol, style: fitted),
                          Expanded(
                            child: TextField(
                              controller: controller,
                              onChanged: onChanged,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [ZlAmountFormatter(maxDecimals: currency.decimals)],
                              cursorColor: c.brand,
                              style: fitted,
                              decoration: InputDecoration.collapsed(
                                hintText: '0',
                                hintStyle: fitted.copyWith(color: c.inkPlaceholder),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: ZlSpace.s3),
          ZlChip(
            label: currency.code,
            leading: ZlFlag.currency(currency),
            trailing: ZlIcons.chevronDown,
            onTap: onPickCurrency,
          ),
        ],
      ),
    );
    return readOnlyText == null ? ZlFocusArea(child: card) : card;
  }
}
