import 'package:flutter/services.dart';

class PaymentAmountFormatter extends TextInputFormatter {
  const PaymentAmountFormatter();

  static final RegExp _shape = RegExp(r'^\d*\.?\d{0,2}$');

  static String group(String raw) {
    final parts = raw.split('.');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return parts.length > 1 ? '$whole.${parts[1]}' : whole;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.replaceAll(',', '');
    if (!_shape.hasMatch(raw)) return oldValue;
    final text = group(raw);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
