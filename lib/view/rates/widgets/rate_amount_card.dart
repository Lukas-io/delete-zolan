import 'package:flutter/material.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_amount_fit.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/rates/rate_currency.dart';

class RateAmountCard extends StatefulWidget {
  const RateAmountCard({
    super.key,
    required this.label,
    required this.currency,
    required this.controller,
    required this.onChanged,
    this.onPickCurrency,
  });

  final String label;
  final RateCurrency currency;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onPickCurrency;

  @override
  State<RateAmountCard> createState() => _RateAmountCardState();
}

class _RateAmountCardState extends State<RateAmountCard> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_refresh);
  }

  @override
  void didUpdateWidget(RateAmountCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_refresh);
    widget.controller.addListener(_refresh);
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    widget.controller.removeListener(_refresh);
    _focus.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final valueStyle = context.type.h1;
    final text = widget.controller.text;
    final isActive = text.isNotEmpty || _focus.hasFocus;
    TextStyle symbolStyle(TextStyle fitted) => fitted.copyWith(color: isActive ? c.ink : c.inkPlaceholder);
    return TextFieldTapRegion(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _focus.requestFocus,
        child: ZlFieldFrame(
          radius: ZlRadius.card,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.label, style: context.type.bodyMedium),
                    const SizedBox(height: ZlSpace.s1),
                    ZlAmountFit(
                      text: '${widget.currency.symbol}${text.isEmpty ? '0' : text}',
                      style: valueStyle,
                      builder: (fitted) => Row(
                        children: [
                          Text(widget.currency.symbol, style: symbolStyle(fitted)),
                          Expanded(
                            child: TextField(
                              controller: widget.controller,
                              focusNode: _focus,
                              onChanged: widget.onChanged,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [ZlAmountFormatter(maxDecimals: widget.currency.decimals)],
                              scrollPadding: ZlInput.scrollPadding,
                              cursorColor: c.brand,
                              style: fitted,
                              decoration: InputDecoration.collapsed(
                                hintText: _focus.hasFocus ? null : '0',
                                hintStyle: fitted.copyWith(color: c.inkPlaceholder),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ZlSpace.s3),
              _CurrencyChip(currency: widget.currency, onTap: widget.onPickCurrency),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({required this.currency, this.onTap});

  final RateCurrency currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      label: currency.code,
      excludeSemantics: true,
      child: ZlPressable(
        onTap: onTap,
        child: Container(
          height: ZlSize.chip,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
          decoration: ShapeDecoration(
            shape: StadiumBorder(side: BorderSide(color: c.line)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZlFlag(asset: currency.flagAsset),
              const SizedBox(width: ZlSpace.s1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s1),
                child: Text(currency.code, style: context.type.bodyMedium),
              ),
              ZlIcon(ZlIcons.chevronDown, size: ZlSize.iconField, color: c.inkSubtle),
            ],
          ),
        ),
      ),
    );
  }
}
