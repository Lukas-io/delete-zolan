import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/payment/recipient_form_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/validation/zl_validation.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/view/common/zl_rx_text.dart';

class RecipientTextField extends StatefulWidget {
  const RecipientTextField({
    super.key,
    required this.field,
    required this.form,
    this.label,
    this.placeholder,
    this.validate,
    this.maxLength,
    this.focusNode,
    this.isLast = false,
    this.trailingBuilder,
  });

  final RecipientField field;
  final RecipientFormController form;
  final String? label;
  final String? placeholder;
  final ZlValidation Function(String value)? validate;
  final int? maxLength;
  final FocusNode? focusNode;
  final bool isLast;
  final Widget? Function(BuildContext context)? trailingBuilder;

  @override
  State<RecipientTextField> createState() => _RecipientTextFieldState();
}

class _RecipientTextFieldState extends State<RecipientTextField> {
  late final ZlRxText _text = ZlRxText(widget.form.textOf(widget.field));
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    _text.dispose();
    super.dispose();
  }

  TextInputType? get _keyboard {
    if (widget.field == RecipientField.phone) return TextInputType.phone;
    return widget.field.isDigits ? TextInputType.number : null;
  }

  TextCapitalization get _capitalization {
    final isNamed =
        widget.field.isPerson || widget.field == RecipientField.address || widget.field == RecipientField.city;
    return isNamed ? TextCapitalization.words : TextCapitalization.none;
  }

  String? _error(String value) {
    final check = widget.validate;
    if (check == null || _focus.hasFocus || value.isEmpty) return null;
    final validation = check(value);
    return validation.isValid ? null : validation.message;
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) widget.form.setValue(widget.field, text);
  }

  Widget? _trailing(BuildContext context) {
    if (widget.field == RecipientField.walletAddress) {
      return ZlPressable.text(
        onTap: _paste,
        child: Text(context.strings.paymentPaste, style: context.type.smallBold.copyWith(color: context.colors.brand)),
      );
    }
    return widget.trailingBuilder?.call(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, _) => Obx(() {
        final value = widget.form.textOf(widget.field).value.trim();
        return ZlTextField(
          label: widget.label ?? context.strings.paymentFieldLabel(widget.field.name),
          placeholder:
              widget.placeholder ??
              context.strings.paymentFieldPlaceholder(
                widget.field.name,
                '',
                context.strings.paymentFieldLabel(widget.field.name),
              ),
          controller: _text.controller,
          focusNode: _focus,
          keyboardType: _keyboard,
          textInputAction: widget.isLast ? TextInputAction.done : TextInputAction.next,
          textCapitalization: _capitalization,
          inputFormatters: widget.field.isDigits ? [FilteringTextInputFormatter.digitsOnly] : null,
          maxLength: widget.maxLength,
          onChanged: (text) => widget.form.setValue(widget.field, text),
          error: _error(value),
          trailing: _trailing(context),
        );
      }),
    );
  }
}
