import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';

class TransactionProcessingScreen extends StatelessWidget {
  const TransactionProcessingScreen({super.key, required this.onDone});

  static const String _asset = 'assets/images/payment/transaction_processing.png';
  static const double _artSize = 140;

  final ZlTapCallback onDone;

  @override
  Widget build(BuildContext context) {
    return ZlResultScreen(
      art: Image.asset(_asset, width: _artSize, height: _artSize, excludeFromSemantics: true),
      title: context.strings.transactionProcessingTitle,
      body: context.strings.transactionProcessingBody,
      primaryLabel: context.strings.commonDone,
      onPrimary: onDone,
    );
  }
}
