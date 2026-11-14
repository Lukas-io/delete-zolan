import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet.dart';

class AccountField {
  const AccountField({required this.label, required this.value, this.isCopyable = true});

  final String label;
  final String value;
  final bool isCopyable;

  static List<AccountField> of(Wallet wallet) {
    final details = wallet.accountDetails;
    if (details == null) return const [];
    final number = details.accountNumber ?? '';
    final bank = details.bankName ?? '';
    return switch (wallet.currency) {
      Currency.usd => [
        AccountField(label: WalletCopy.accountNumber, value: number),
        const AccountField(label: WalletCopy.accountType, value: WalletCopy.accountTypeChecking),
        AccountField(label: WalletCopy.achRouting, value: details.routingNumber ?? ''),
        AccountField(label: WalletCopy.bankName, value: bank),
        const AccountField(label: WalletCopy.bankAddress, value: WalletCopy.bankAddressValue),
        AccountField(label: WalletCopy.accountName, value: details.accountName, isCopyable: false),
      ],
      Currency.gbp => [
        AccountField(label: WalletCopy.accountNumber, value: number),
        AccountField(label: WalletCopy.bankName, value: bank),
        AccountField(label: WalletCopy.swiftCode, value: details.swiftCode ?? ''),
        const AccountField(label: WalletCopy.bankAddress, value: WalletCopy.bankAddressValue),
        AccountField(label: WalletCopy.accountName, value: details.accountName, isCopyable: false),
      ],
      Currency.eur => [
        AccountField(label: WalletCopy.accountNumber, value: number),
        const AccountField(label: WalletCopy.accountType, value: WalletCopy.accountTypeChecking),
        AccountField(label: WalletCopy.bankName, value: bank),
        AccountField(label: WalletCopy.ibanCode, value: number),
        AccountField(label: WalletCopy.swiftCode, value: details.swiftCode ?? ''),
        const AccountField(label: WalletCopy.bankAddress, value: WalletCopy.bankAddressValue),
        AccountField(label: WalletCopy.accountName, value: details.accountName, isCopyable: false),
      ],
      _ => [
        AccountField(label: WalletCopy.accountNumber, value: number),
        AccountField(label: WalletCopy.bankName, value: bank),
        AccountField(label: WalletCopy.accountName, value: details.accountName, isCopyable: false),
      ],
    };
  }

  static List<AccountField> bankTransfer(Wallet wallet) {
    final details = wallet.accountDetails;
    if (details == null) return const [];
    return [
      AccountField(label: WalletCopy.accountNumber, value: details.accountNumber ?? ''),
      AccountField(label: WalletCopy.bankName, value: details.bankName ?? ''),
      AccountField(label: WalletCopy.accountName, value: details.accountName, isCopyable: false),
    ];
  }
}
