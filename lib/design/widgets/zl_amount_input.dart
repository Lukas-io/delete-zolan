import 'package:flutter/material.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_currency_chip.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/model/common/currency.dart';

class ZlAmountInput extends StatefulWidget {
  const ZlAmountInput({
    super.key,
    required this.label,
    required this.currency,
    this.controller,
    this.focusNode,
    this.onCurrencyTap,
    this.onChanged,
    this.helper,
    this.error,
    this.readOnly = false,
    this.autofocus = false,
    this.placeholder = '0',
    this.sensitivity = ZlFieldSensitivity.financial,
  });

  final String label;
  final Currency currency;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final VoidCallback? onCurrencyTap;
  final ValueChanged<String>? onChanged;
  final String? helper;
  final String? error;
  final bool readOnly;
  final bool autofocus;
  final String placeholder;
  final ZlFieldSensitivity sensitivity;

  @override
  State<ZlAmountInput> createState() => _ZlAmountInputState();
}

class _ZlAmountInputState extends State<ZlAmountInput> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller?.addListener(_refresh);
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    widget.controller?.removeListener(_refresh);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    final hasValue = widget.controller?.text.isNotEmpty ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFieldTapRegion(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _focus.requestFocus,
            child: ZlFieldFrame(
              radius: ZlRadius.card,
              isFocused: _focus.hasFocus,
              hasError: widget.error != null,
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.label, style: type.bodyMedium.copyWith(color: hasValue ? c.ink : c.inkMuted)),
                        const SizedBox(height: ZlSpace.s1),
                        TextField(
                          controller: widget.controller,
                          focusNode: _focus,
                          autofocus: widget.autofocus,
                          readOnly: widget.readOnly,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          autocorrect: widget.sensitivity.allowsSuggestions,
                          enableSuggestions: widget.sensitivity.allowsSuggestions,
                          enableIMEPersonalizedLearning: widget.sensitivity.learnsFromInput,
                          inputFormatters: [
                            ZlAmountFormatter(maxDecimals: widget.currency.decimals, grouped: false),
                          ],
                          onChanged: widget.onChanged,
                          scrollPadding: ZlInput.scrollPadding,
                          style: type.h1.copyWith(color: c.ink),
                          cursorColor: c.brand,
                          decoration: InputDecoration.collapsed(
                            hintText: widget.placeholder,
                            hintStyle: type.h1.copyWith(color: c.inkPlaceholder),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: ZlSpace.s3),
                  ZlCurrencyChip(currency: widget.currency, onTap: widget.onCurrencyTap),
                ],
              ),
            ),
          ),
        ),
        if (widget.helper != null || widget.error != null) ...[
          const SizedBox(height: ZlSpace.s2),
          ZlFieldHelper(helper: widget.helper, error: widget.error),
        ],
      ],
    );
  }
}
