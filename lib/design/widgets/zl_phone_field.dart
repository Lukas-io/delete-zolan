import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/format/zl_phone_format.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_focus_area.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';

@immutable
class ZlDialCode {
  const ZlDialCode(this.country, this.dial, this.flagAsset);

  final String country;
  final String dial;
  final String flagAsset;

  static const ZlDialCode nigeria = ZlDialCode('Nigeria', '+234', 'assets/flags/ngn.svg');

  static const List<ZlDialCode> all = [
    nigeria,
    ZlDialCode('Ghana', '+233', 'assets/flags/ghs.svg'),
    ZlDialCode('South Africa', '+27', 'assets/flags/zar.svg'),
    ZlDialCode('Kenya', '+254', 'assets/flags/kes.svg'),
    ZlDialCode('United States of America', '+1', 'assets/flags/usd.svg'),
    ZlDialCode('China', '+86', 'assets/flags/cny.svg'),
  ];

  @override
  bool operator ==(Object other) => other is ZlDialCode && other.dial == dial && other.country == country;

  @override
  int get hashCode => Object.hash(country, dial);
}

class ZlPhoneField extends StatefulWidget {
  const ZlPhoneField({
    super.key,
    this.label = Copy.phoneLabel,
    this.placeholder = Copy.phonePlaceholder,
    this.controller,
    this.focusNode,
    this.dialCode = ZlDialCode.nigeria,
    this.onDialTap,
    this.helper,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.sensitivity = ZlFieldSensitivity.financial,
  });

  final String? label;
  final String placeholder;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ZlDialCode dialCode;
  final VoidCallback? onDialTap;
  final String? helper;
  final String? error;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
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
    if (oldWidget.dialCode.dial != widget.dialCode.dial) _reformat();
  }

  void _reformat() {
    final controller = widget.controller;
    if (controller == null) return;
    final text = ZlPhoneFormat.format(controller.text, widget.dialCode.dial);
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
        if (widget.label != null) ...[ZlFieldLabel(widget.label!), const SizedBox(height: ZlSpace.s1)],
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
                        ZlFlag(asset: widget.dialCode.flagAsset),
                        const SizedBox(width: ZlSpace.s1),
                        Text(widget.dialCode.dial, style: type.bodyMedium.copyWith(color: c.inkMuted)),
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
                      autofillHints: widget.sensitivity.allowedHints(const [AutofillHints.telephoneNumberNational]),
                      autocorrect: widget.sensitivity.allowsSuggestions,
                      enableSuggestions: widget.sensitivity.allowsSuggestions,
                      enableIMEPersonalizedLearning: widget.sensitivity.learnsFromInput,
                      inputFormatters: [ZlPhoneFormatter(widget.dialCode.dial)],
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      scrollPadding: ZlInput.scrollPadding,
                      style: type.bodyMedium,
                      cursorColor: c.brand,
                      decoration: InputDecoration.collapsed(
                        hintText: widget.placeholder,
                        hintStyle: type.bodyMedium.copyWith(color: c.inkPlaceholder),
                      ),
                    ),
                  ),
                ),
              ],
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
