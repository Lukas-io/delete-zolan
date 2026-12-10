import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_form_errors.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_pickers.dart';
import 'package:zolan/model/common/zl_country.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class KybTextField extends StatefulWidget {
  const KybTextField({
    super.key,
    required this.label,
    required this.initial,
    required this.onChanged,
    required this.errors,
    required this.field,
    this.placeholder,
    this.helper,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.capitalization = TextCapitalization.sentences,
    this.sensitivity = ZlFieldSensitivity.personal,
  });

  final String label;
  final String initial;
  final ValueChanged<String> onChanged;
  final ZlFormErrors errors;
  final String field;
  final String? placeholder;
  final String? helper;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization capitalization;
  final ZlFieldSensitivity sensitivity;

  @override
  State<KybTextField> createState() => _KybTextFieldState();
}

class _KybTextFieldState extends State<KybTextField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlTextField(
        label: widget.label,
        placeholder: widget.placeholder ?? widget.label,
        helper: widget.helper,
        error: widget.errors.fieldErrorOf(widget.field),
        controller: _controller,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        textCapitalization: widget.capitalization,
        sensitivity: widget.sensitivity,
        onChanged: (value) {
          widget.errors.clearFieldError(widget.field);
          widget.onChanged(value);
        },
      ),
    );
  }
}

class KybPhoneField extends StatefulWidget {
  const KybPhoneField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.dial,
    required this.initial,
    required this.onChanged,
    required this.onDialChanged,
    required this.errors,
    required this.field,
  });

  final String label;
  final String placeholder;
  final String dial;
  final String initial;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onDialChanged;
  final ZlFormErrors errors;
  final String field;

  @override
  State<KybPhoneField> createState() => _KybPhoneFieldState();
}

class _KybPhoneFieldState extends State<KybPhoneField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  ZlCountry get _country => ZlCountries.to.byDial(widget.dial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDial() async {
    final picked = await showZlCountrySheet(
      context,
      title: context.strings.authSignupDialSheetTitle,
      selected: _country,
      showsDial: true,
    );
    if (picked != null) widget.onDialChanged(picked.dial);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlPhoneField(
        label: widget.label,
        placeholder: widget.placeholder,
        error: widget.errors.fieldErrorOf(widget.field),
        controller: _controller,
        country: _country,
        onDialTap: _pickDial,
        sensitivity: ZlFieldSensitivity.personal,
        textInputAction: TextInputAction.next,
        onChanged: (value) {
          widget.errors.clearFieldError(widget.field);
          widget.onChanged(value);
        },
      ),
    );
  }
}
