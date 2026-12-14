import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zolan/core/services/zl_sms_autofill.dart';
import 'package:zolan/design/motion/zl_shake.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';

class ZlOtpInput extends StatefulWidget {
  const ZlOtpInput({
    super.key,
    this.length = 6,
    this.controller,
    this.error,
    this.onCompleted,
    this.onChanged,
    this.autofocus = true,
    this.isMasked = false,
    this.showsErrorText = true,
    this.sensitivity = ZlFieldSensitivity.financial,
  });

  final int length;
  final TextEditingController? controller;
  final String? error;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final bool isMasked;
  final bool showsErrorText;
  final ZlFieldSensitivity sensitivity;

  @override
  State<ZlOtpInput> createState() => _ZlOtpInputState();
}

class _ZlOtpInputState extends State<ZlOtpInput> {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  final FocusNode _focus = FocusNode();
  late final ZlSmsAutofill _sms = ZlSmsAutofill(codeLength: widget.length, onCode: _onSmsCode);
  int _errorSignal = 0;

  @override
  void didUpdateWidget(ZlOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.error != null && widget.error != oldWidget.error) _errorSignal++;
  }

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ZlRouteFocus.request(context, _focus);
      });
    }
    _focus.addListener(_refresh);
    _controller.addListener(_refresh);
    _sms.start();
  }

  void _refresh() {
    if (_controller.text.isEmpty) _sms.start();
    setState(() {});
  }

  void _onSmsCode(String code) {
    if (!mounted || _controller.text.length == widget.length) return;
    _controller.value = TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
    _onChanged(code);
  }

  @override
  void dispose() {
    _sms.stop();
    _focus.dispose();
    _controller.removeListener(_refresh);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final active = code.length.clamp(0, widget.length - 1);
    final hasError = widget.error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZlShake(
          signal: _errorSignal,
          child: Stack(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _focus.requestFocus,
                child: ZlOtpRow(
                  count: widget.length,
                  itemBuilder: (i) => ZlOtpBox(
                    digit: i < code.length ? code[i] : null,
                    isMasked: widget.isMasked,
                    isFocused: _focus.hasFocus && i == active,
                    hasError: hasError,
                  ),
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    keyboardType: TextInputType.number,
                    autofillHints: widget.sensitivity.allowedHints(const [AutofillHints.oneTimeCode]),
                    autocorrect: widget.sensitivity.allowsSuggestions,
                    enableSuggestions: widget.sensitivity.allowsSuggestions,
                    enableIMEPersonalizedLearning: widget.sensitivity.learnsFromInput,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    showCursor: false,
                    enableInteractiveSelection: false,
                    onChanged: _onChanged,
                    decoration: const InputDecoration.collapsed(hintText: ''),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.showsErrorText) ZlFieldHelper(error: widget.error, gap: ZlSpace.s2, warns: false),
      ],
    );
  }
}

class ZlOtpRow extends StatelessWidget {
  const ZlOtpRow({super.key, required this.count, required this.itemBuilder});

  final int count;
  final Widget Function(int index) itemBuilder;

  static const double _gap = ZlSpace.s2;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fill = (constraints.maxWidth - _gap * (count - 1)) / count;
        final box = fill.clamp(0.0, ZlSize.otpBoxMax);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              SizedBox.square(dimension: box, child: itemBuilder(i)),
            ],
          ],
        );
      },
    );
  }
}

class ZlOtpBox extends StatelessWidget {
  const ZlOtpBox({
    super.key,
    this.digit,
    this.isMasked = false,
    this.isFocused = false,
    this.hasError = false,
    this.isFilledMark = false,
  });

  final String? digit;
  final bool isMasked;
  final bool isFocused;
  final bool hasError;
  final bool isFilledMark;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasContent = digit != null || isFilledMark;
    final Widget content = !hasContent
        ? const SizedBox.shrink()
        : (isMasked || isFilledMark)
        ? Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle),
          )
        : Text(digit!, style: context.type.bodyBold.copyWith(color: c.banner));
    return SizedBox.expand(
      child: ZlFieldFrame(
        isFocused: isFocused,
        hasError: hasError,
        focusBorder: c.brand,
        restingBorder: c.line,
        ringSpread: ZlSize.otpFocusRing,
        padding: EdgeInsets.zero,
        child: Center(child: content),
      ),
    );
  }
}
