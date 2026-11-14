import 'package:flutter/widgets.dart';
import 'package:zolan/design/widgets/zl_pin_sheet.dart';

sealed class TransactionAuth {
  const TransactionAuth();
}

final class PinAuth extends TransactionAuth {
  const PinAuth._(this.pin);

  final String pin;
}

abstract final class ZlStepUp {
  static const String pinMethod = 'pin';

  static TransactionAuth fromPin(String pin) => PinAuth._(pin);

  static bool canSatisfy(Iterable<Object?> methods) => methods.isEmpty || methods.contains(pinMethod);

  static Future<T?> authorise<T>(
    BuildContext context, {
    required String title,
    required Future<ZlPinSheetResult<T>> Function(TransactionAuth auth) attempt,
    String? subtitle,
  }) {
    return showZlPinSheet<T>(
      context,
      title: title,
      subtitle: subtitle,
      onSubmit: (pin) => attempt(PinAuth._(pin)),
    );
  }
}
