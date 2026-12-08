import 'package:zolan/model/wallet/wallet.dart';

enum AccountFieldKind {
  accountNumber,
  accountType,
  achRouting,
  bankName,
  bankAddress,
  accountName,
  swiftCode,
  ibanCode,
}

class AccountField {
  const AccountField({required this.kind, this.value, this.isCopyable = true});

  final AccountFieldKind kind;
  final String? value;
  final bool isCopyable;

  static List<AccountField> of(Wallet wallet) {
    final details = wallet.accountDetails;
    if (details == null) return const [];
    final number = details.accountNumber ?? '';
    final bank = details.bankName ?? '';
    final name = AccountField(kind: AccountFieldKind.accountName, value: details.accountName, isCopyable: false);
    const type = AccountField(kind: AccountFieldKind.accountType);
    const address = AccountField(kind: AccountFieldKind.bankAddress);
    final accountNumber = AccountField(kind: AccountFieldKind.accountNumber, value: number);
    final bankName = AccountField(kind: AccountFieldKind.bankName, value: bank);
    final swift = AccountField(kind: AccountFieldKind.swiftCode, value: details.swiftCode ?? '');
    return switch (wallet.currency.code) {
      'USD' => [
        accountNumber,
        type,
        AccountField(kind: AccountFieldKind.achRouting, value: details.routingNumber ?? ''),
        bankName,
        address,
        name,
      ],
      'GBP' => [accountNumber, bankName, swift, address, name],
      'EUR' => [
        accountNumber,
        type,
        bankName,
        AccountField(kind: AccountFieldKind.ibanCode, value: number),
        swift,
        address,
        name,
      ],
      _ => [accountNumber, bankName, name],
    };
  }

  static List<AccountField> bankTransfer(Wallet wallet) {
    final details = wallet.accountDetails;
    if (details == null) return const [];
    return [
      AccountField(kind: AccountFieldKind.accountNumber, value: details.accountNumber ?? ''),
      AccountField(kind: AccountFieldKind.bankName, value: details.bankName ?? ''),
      AccountField(kind: AccountFieldKind.accountName, value: details.accountName, isCopyable: false),
    ];
  }
}
