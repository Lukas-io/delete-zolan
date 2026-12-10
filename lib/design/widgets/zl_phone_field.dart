import 'package:flutter/material.dart';
import 'package:zolan/core/format/zl_phone_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_focus_area.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';
import 'package:zolan/model/common/zl_country.dart';

class ZlPhoneField extends StatefulWidget {
  const ZlPhoneField({
    super.key,
    this.label,
    this.placeholder,
    this.controller,
    this.focusNode,
    required this.country,
    this.onDialTap,
    this.helper,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofocus = false,
    this.sensitivity = ZlFieldSensitivity.financial,
  });

  final String? label;
  final String? placeholder;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ZlCountry country;
  final VoidCallback? onDialTap;
  final String? helper;
  final String? error;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final ZlFieldSensitivity sensitivity;

  @override
  State<ZlPhoneField> createState() => _ZlPhoneFieldState();
}

class _ZlPhoneFieldState extends State<ZlPhoneField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ZlRouteFocus.request(context, _focus);
      });
    }
    _focus.addListener(_refresh);
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  void didUpdateWidget(ZlPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.country.dial != widget.country.dial) _reformat();
  }

  void _reformat() {
    final controller = widget.controller;
    if (controller == null) return;
    final text = ZlPhoneFormat.format(controller.text, widget.country.dial);
    if (text == controller.text) return;
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onChanged?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZlFieldLabel(widget.label ?? context.strings.commonPhoneLabel),
        const SizedBox(height: ZlSpace.s1),
        ZlFocusArea(
          child: ZlFieldFrame(
            height: ZlSize.field,
            isFocused: _focus.hasFocus,
            hasError: widget.error != null,
            focusBorder: c.brand,
            padding: EdgeInsets.zero,
            child: Row(
              children: [
                ZlPressable.text(
                  onTap: widget.onDialTap,
                  child: Padding(
                    padding: const EdgeInsets.only(left: ZlSpace.s3, right: ZlSpace.s2),
                    child: Row(
                      children: [
                        ZlFlag(asset: widget.country.flagAsset),
                        const SizedBox(width: ZlSpace.s1),
                        Text(widget.country.dial, style: type.bodyMedium.copyWith(color: c.inkMuted)),
                        const SizedBox(width: ZlSpace.s1),
                        ZlIcon(ZlIcons.chevronDown, size: ZlSize.iconField, color: c.inkSubtle),
                      ],
                    ),
                  ),
                ),
                Container(width: 1, color: c.control),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focus,
                      keyboardType: TextInputType.phone,
                      textInputAction: widget.textInputAction,
                      autofillHints: widget.sensitivity.allowedHints(const [AutofillHints.telephoneNumberNational]),
                      autocorrect: widget.sensitivity.allowsSuggestions,
                      enableSuggestions: widget.sensitivity.allowsSuggestions,
                      enableIMEPersonalizedLearning: widget.sensitivity.learnsFromInput,
                      inputFormatters: [ZlPhoneFormatter(widget.country.dial)],
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      scrollPadding: ZlInput.scrollPadding,
                      style: type.bodyMedium,
                      cursorColor: c.brand,
                      decoration: InputDecoration.collapsed(
                        hintText: widget.placeholder ?? context.strings.commonPhonePlaceholder,
                        hintStyle: type.bodyMedium.copyWith(color: c.inkPlaceholder),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ZlFieldHelper(helper: widget.helper, error: widget.error, gap: ZlSpace.s1),
      ],
    );
  }
}
