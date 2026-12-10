import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/widgets/zl_amount_fit.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_currency_chip.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';
import 'package:zolan/model/common/currency.dart';

class ExchangeInput extends StatefulWidget {
  const ExchangeInput({
    super.key,
    required this.label,
    required this.currency,
    this.onCurrencyTap,
    this.controller,
    this.onChanged,
    this.displayValue,
    this.hasError = false,
    this.autofocus = false,
  });

  final String label;
  final Currency currency;
  final VoidCallback? onCurrencyTap;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? displayValue;
  final bool hasError;
  final bool autofocus;

  bool get isEditable => controller != null;

  @override
  State<ExchangeInput> createState() => _ExchangeInputState();
}

class _ExchangeInputState extends State<ExchangeInput> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ZlRouteFocus.request(context, _focus);
      });
    }
    _focus.addListener(_refresh);
    widget.controller?.addListener(_refresh);
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    widget.controller?.removeListener(_refresh);
    _focus.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  bool get _hasValue => widget.isEditable ? widget.controller!.text.isNotEmpty : (widget.displayValue ?? '').isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    final isActive = _hasValue || _focus.hasFocus;
    final valueStyle = type.h1.copyWith(color: c.ink);
    final shown = widget.isEditable ? widget.controller!.text : (widget.displayValue ?? '');
    Widget symbol(TextStyle valueStyle) =>
        Text(widget.currency.symbol, style: valueStyle.copyWith(color: isActive ? c.ink : c.inkPlaceholder));
    Widget value(TextStyle valueStyle) => widget.isEditable
        ? TextField(
            controller: widget.controller,
            focusNode: _focus,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            inputFormatters: [ZlAmountFormatter(maxDecimals: widget.currency.decimals)],
            onChanged: widget.onChanged,
            scrollPadding: ZlInput.scrollPadding,
            style: valueStyle,
            cursorColor: c.brand,
            decoration: InputDecoration.collapsed(
              hintText: _focus.hasFocus ? null : '0',
              hintStyle: valueStyle.copyWith(color: c.inkPlaceholder),
            ),
          )
        : ZlRoll(
            text: _hasValue ? widget.displayValue! : '0',
            style: valueStyle.copyWith(color: _hasValue ? c.ink : c.inkPlaceholder),
          );
    return TextFieldTapRegion(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.isEditable ? _focus.requestFocus : null,
        child: ZlFieldFrame(
          radius: ZlRadius.card,
          hasError: widget.hasError,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.label, style: type.bodyMedium),
                    const SizedBox(height: ZlSpace.s1),
                    ZlAmountFit(
                      text: '${widget.currency.symbol}${shown.isEmpty ? '0' : shown}',
                      style: valueStyle,
                      builder: (fitted) => Row(
                        children: [
                          symbol(fitted),
                          Expanded(child: value(fitted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ZlSpace.s3),
              ZlCurrencyChip.currency(widget.currency, onTap: widget.onCurrencyTap),
            ],
          ),
        ),
      ),
    );
  }
}
