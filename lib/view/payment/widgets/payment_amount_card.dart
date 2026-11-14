import 'package:flutter/material.dart';
import 'package:zolan/design/widgets/zl_amount_fit.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_focus_area.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';

class PaymentCurrencyChip extends StatelessWidget {
  const PaymentCurrencyChip({
    super.key,
    required this.code,
    required this.flagAsset,
    this.onTap,
  });

  final String code;
  final String flagAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      label: code,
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
              ZlFlag(asset: flagAsset),
              const SizedBox(width: ZlSpace.s1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s1),
                child: Text(code, style: context.type.bodyMedium),
              ),
              ZlIcon(
                ZlIcons.chevronDown,
                size: ZlSize.iconField,
                color: c.inkSubtle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaymentAmountCard extends StatefulWidget {
  const PaymentAmountCard({
    super.key,
    required this.label,
    required this.symbol,
    required this.chip,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.balance,
    this.value,
    this.error,
    this.autofocus = false,
    this.decimals = 2,
  });

  final String label;
  final String symbol;
  final Widget chip;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final String? balance;
  final String? value;
  final String? error;
  final bool autofocus;
  final int decimals;

  @override
  State<PaymentAmountCard> createState() => _PaymentAmountCardState();
}

class _PaymentAmountCardState extends State<PaymentAmountCard> {
  static const double _stripHeight = 28;

  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  bool get _isEditable => widget.controller != null;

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
    _ownFocus?.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  bool get _hasValue => _isEditable
      ? widget.controller!.text.isNotEmpty
      : (widget.value?.isNotEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    final tone = _hasValue ? c.ink : c.control;
    final amountStyle = type.h1.copyWith(color: tone);
    final shown = _isEditable ? widget.controller!.text : (widget.value ?? '');
    Widget field(TextStyle amountStyle) => _isEditable
        ? TextField(
            controller: widget.controller,
            focusNode: _focus,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [ZlAmountFormatter(maxDecimals: widget.decimals)],
            onChanged: widget.onChanged,
            scrollPadding: ZlInput.scrollPadding,
            style: amountStyle,
            cursorColor: c.brand,
            decoration: InputDecoration.collapsed(
              hintText: '0',
              hintStyle: amountStyle.copyWith(color: c.control),
            ),
          )
        : Text(widget.value ?? '0', maxLines: 1, style: amountStyle);
    final frame = ZlFieldFrame(
      radius: ZlRadius.card,
      isFocused: _focus.hasFocus,
      hasError: widget.error != null,
      padding: const EdgeInsets.symmetric(
        horizontal: ZlSpace.s3,
        vertical: 14,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: type.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: ZlSpace.s1),
                ZlAmountFit(
                  text: '${widget.symbol}${shown.isEmpty ? '0' : shown}',
                  style: amountStyle,
                  builder: (fitted) => Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(widget.symbol, style: fitted),
                      Expanded(child: field(fitted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: ZlSpace.s3),
          widget.chip,
        ],
      ),
    );
    final card = _isEditable ? ZlFocusArea(child: frame) : frame;
    final hasStrip = widget.balance != null;
    final stacked = Stack(
      children: [
        if (hasStrip)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _stripHeight + ZlRadius.card,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.fill,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(ZlRadius.card),
                ),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: _stripHeight,
                  child: Center(
                    child: Text(widget.balance!, style: type.bodyMedium),
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(top: hasStrip ? _stripHeight : 0),
          child: card,
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        stacked,
        if (widget.error != null) ...[
          const SizedBox(height: ZlSpace.s1h),
          ZlFieldHelper(error: widget.error),
        ],
      ],
    );
  }
}
