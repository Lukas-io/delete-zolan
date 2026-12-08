import 'package:zolan/core/l10n/zl_l10n.dart';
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
    return switch (wallet.currency.code) {
      'USD' => [
        AccountField(label: ZlL10n.strings.walletAccountNumber, value: number),
        AccountField(label: ZlL10n.strings.walletAccountType, value: ZlL10n.strings.walletAccountTypeChecking),
        AccountField(label: ZlL10n.strings.walletAchRouting, value: details.routingNumber ?? ''),
        AccountField(label: ZlL10n.strings.walletBankName, value: bank),
        AccountField(label: ZlL10n.strings.walletBankAddress, value: ZlL10n.strings.walletBankAddressValue),
        AccountField(label: ZlL10n.strings.walletAccountName, value: details.accountName, isCopyable: false),
      ],
      'GBP' => [
        AccountField(label: ZlL10n.strings.walletAccountNumber, value: number),
        AccountField(label: ZlL10n.strings.walletBankName, value: bank),
        AccountField(label: ZlL10n.strings.walletSwiftCode, value: details.swiftCode ?? ''),
        AccountField(label: ZlL10n.strings.walletBankAddress, value: ZlL10n.strings.walletBankAddressValue),
        AccountField(label: ZlL10n.strings.walletAccountName, value: details.accountName, isCopyable: false),
      ],
      'EUR' => [
        AccountField(label: ZlL10n.strings.walletAccountNumber, value: number),
        AccountField(label: ZlL10n.strings.walletAccountType, value: ZlL10n.strings.walletAccountTypeChecking),
        AccountField(label: ZlL10n.strings.walletBankName, value: bank),
        AccountField(label: ZlL10n.strings.walletIbanCode, value: number),
        AccountField(label: ZlL10n.strings.walletSwiftCode, value: details.swiftCode ?? ''),
        AccountField(label: ZlL10n.strings.walletBankAddress, value: ZlL10n.strings.walletBankAddressValue),
        AccountField(label: ZlL10n.strings.walletAccountName, value: details.accountName, isCopyable: false),
      ],
      _ => [
        AccountField(label: ZlL10n.strings.walletAccountNumber, value: number),
        AccountField(label: ZlL10n.strings.walletBankName, value: bank),
        AccountField(label: ZlL10n.strings.walletAccountName, value: details.accountName, isCopyable: false),
      ],
    };
  }

  static List<AccountField> bankTransfer(Wallet wallet) {
    final details = wallet.accountDetails;
    if (details == null) return const [];
    return [
      AccountField(label: ZlL10n.strings.walletAccountNumber, value: details.accountNumber ?? ''),
      AccountField(label: ZlL10n.strings.walletBankName, value: details.bankName ?? ''),
      AccountField(label: ZlL10n.strings.walletAccountName, value: details.accountName, isCopyable: false),
    ];
  }
}
