import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zolan/core/copy/rates_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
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

  static final TextInputFormatter _decimals = FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = context.type.h2;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: 14),
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(ZlRadius.md),
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(RatesCopy.amountToSend, style: context.type.bodyMedium.copyWith(color: c.inkPlaceholder)),
                const SizedBox(height: ZlSpace.s1),
                if (readOnlyText != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ZlRoll(text: readOnlyText!, style: style),
                  )
                else
                  Row(
                    children: [
                      Text(currency.symbol, style: style),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          onChanged: onChanged,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [_decimals],
                          cursorColor: c.brand,
                          style: style,
                          decoration: InputDecoration.collapsed(
                            hintText: '0',
                            hintStyle: style.copyWith(color: c.inkPlaceholder),
                          ),
                        ),
                      ),
                    ],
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
  }
}
