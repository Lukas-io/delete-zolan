import 'package:zolan/core/validation/zl_input_rule.dart';

class BankDirectory {
  const BankDirectory({required this.banks, required this.accountNumberRule});

  final List<String> banks;
  final ZlInputRule accountNumberRule;
}
