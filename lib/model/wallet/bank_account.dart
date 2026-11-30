import 'package:zolan/core/format/money_format.dart';

class BankAccount {
  const BankAccount({required this.id, required this.bankName, required this.accountNumber, required this.accountName});

  final String id;
  final String bankName;
  final String accountNumber;
  final String accountName;

  String get maskedNumber => ZlFormat.maskedAccount(accountNumber);

  String get lastDigits =>
      accountNumber.length <= 4 ? accountNumber : accountNumber.substring(accountNumber.length - 4);

  String get counterparty => '$bankName $lastDigits';
}
