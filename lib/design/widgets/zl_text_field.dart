import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';

class ZlTextField extends StatefulWidget {
  const ZlTextField({
    super.key,
    this.label,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.helper,
    this.error,
    this.leading,
    this.trailing,
    this.isObscured = false,
    this.sensitivity,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.autocorrect,
    this.enableSuggestions,
    this.showsClear = false,
    this.inputFormatters,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
  });

  final String? label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? placeholder;
  final String? helper;
  final String? error;
  final Widget? leading;
  final Widget? trailing;
  final bool isObscured;
  final ZlFieldSensitivity? sensitivity;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool? autocorrect;
  final bool? enableSuggestions;
  final bool showsClear;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool autofocus;
  final bool enabled;
  final bool readOnly;

  @override
  State<ZlTextField> createState() => _ZlTextFieldState();
}

class _ZlTextFieldState extends State<ZlTextField> {
  FocusNode? _ownFocus;
  TextEditingController? _ownController;
  bool _hasText = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  TextEditingController? get _controller =>
      widget.controller ?? (widget.showsClear ? (_ownController ??= TextEditingController()) : null);

  ZlFieldSensitivity get _sensitivity =>
      widget.sensitivity ?? ZlFieldSensitivity.forKeyboard(widget.keyboardType, isObscured: widget.isObscured);

  bool get _autocorrect => _sensitivity.allowsSuggestions && (widget.autocorrect ?? true);

  bool get _suggestions => _sensitivity.allowsSuggestions && (widget.enableSuggestions ?? _autocorrect);

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ZlRouteFocus.request(context, _focus);
      });
    }
    _focus.addListener(_refresh);
    _controller?.addListener(_syncText);
    _hasText = _controller?.text.isNotEmpty ?? false;
  }

  @override
  void didUpdateWidget(ZlTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_syncText);
      _controller?.addListener(_syncText);
      _syncText();
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    _controller?.removeListener(_syncText);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _syncText() {
    final hasText = _controller?.text.isNotEmpty ?? false;
    if (hasText != _hasText && mounted) setState(() => _hasText = hasText);
  }

  void _clear() {
    _controller?.clear();
    widget.onChanged?.call('');
  }

  Widget _clearButton(BuildContext context) => Semantics(
    button: true,
    label: context.strings.commonClear,
    excludeSemantics: true,
    child: ZlPressable.text(
      onTap: _clear,
      child: ZlIcon(ZlIcons.close, size: ZlSize.iconField, color: context.colors.inkPlaceholder),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    final hasError = widget.error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[ZlFieldLabel(widget.label!), const SizedBox(height: ZlSpace.s1)],
        TextFieldTapRegion(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap ?? _focus.requestFocus,
            child: ZlFieldFrame(
              height: ZlSize.field,
              isFocused: _focus.hasFocus,
              hasError: hasError,
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
              child: Row(
                children: [
                  if (widget.leading != null) ...[widget.leading!, const SizedBox(width: ZlSpace.s2h)],
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      enabled: widget.enabled,
                      readOnly: widget.readOnly || widget.onTap != null,
                      obscureText: widget.isObscured,
                      obscuringCharacter: '•',
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      textCapitalization: widget.textCapitalization,
                      autofillHints: _sensitivity.allowedHints(widget.autofillHints),
                      autocorrect: _autocorrect,
                      enableSuggestions: _suggestions,
                      enableIMEPersonalizedLearning: _sensitivity.learnsFromInput,
                      smartDashesType: _autocorrect ? _sensitivity.smartDashes : SmartDashesType.disabled,
                      smartQuotesType: _autocorrect ? _sensitivity.smartQuotes : SmartQuotesType.disabled,
                      inputFormatters: widget.inputFormatters,
                      maxLength: widget.maxLength,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      onTap: widget.onTap,
                      scrollPadding: ZlInput.scrollPadding,
                      style: type.bodyMedium,
                      cursorColor: c.brand,
                      decoration: InputDecoration.collapsed(
                        hintText: widget.placeholder,
                        hintStyle: type.bodyMedium.copyWith(color: c.inkPlaceholder),
                      ).copyWith(counterText: ''),
                    ),
                  ),
                  if (widget.showsClear && _hasText && widget.enabled && !widget.readOnly) ...[
                    const SizedBox(width: ZlSpace.s2h),
                    _clearButton(context),
                  ],
                  if (widget.trailing != null) ...[const SizedBox(width: ZlSpace.s2h), widget.trailing!],
                ],
              ),
            ),
          ),
        ),
        if (widget.helper != null || widget.error != null) ...[
          const SizedBox(height: ZlSpace.s1),
          ZlFieldHelper(helper: widget.helper, error: widget.error),
        ],
      ],
    );
  }
}

class ZlPasswordField extends StatefulWidget {
  const ZlPasswordField({
    super.key,
    this.label,
    this.placeholder,
    this.controller,
    this.focusNode,
    this.helper,
    this.error,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  final String? label;
  final String? placeholder;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? helper;
  final String? error;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  State<ZlPasswordField> createState() => _ZlPasswordFieldState();
}

class _ZlPasswordFieldState extends State<ZlPasswordField> {
  bool _isHidden = true;

  @override
  Widget build(BuildContext context) {
    return ZlTextField(
      label: widget.label ?? context.strings.commonPasswordLabel,
      placeholder: widget.placeholder ?? context.strings.commonPasswordPlaceholder,
      controller: widget.controller,
      focusNode: widget.focusNode,
      helper: widget.helper,
      error: widget.error,
      isObscured: _isHidden,
      sensitivity: ZlFieldSensitivity.secret,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      autofocus: widget.autofocus,
      trailing: Semantics(
        button: true,
        label: _isHidden ? context.strings.commonShowPassword : context.strings.commonHidePassword,
        excludeSemantics: true,
        child: ZlPressable.text(
          onTap: () => setState(() => _isHidden = !_isHidden),
          child: ZlIcon(
            _isHidden ? ZlIcons.eyeOff : ZlIcons.eye,
            size: ZlSize.iconField,
            color: context.colors.inkPlaceholder,
          ),
        ),
      ),
    );
  }
}
