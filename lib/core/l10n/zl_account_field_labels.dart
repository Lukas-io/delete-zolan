import 'package:zolan/l10n/zl_strings.dart';
import 'package:zolan/model/wallet/account_field.dart';

extension ZlAccountFieldLabels on ZlStrings {
  String accountFieldLabel(AccountField field) => switch (field.kind) {
    AccountFieldKind.accountNumber => walletAccountNumber,
    AccountFieldKind.accountType => walletAccountType,
    AccountFieldKind.achRouting => walletAchRouting,
    AccountFieldKind.bankName => walletBankName,
    AccountFieldKind.bankAddress => walletBankAddress,
    AccountFieldKind.accountName => walletAccountName,
    AccountFieldKind.swiftCode => walletSwiftCode,
    AccountFieldKind.ibanCode => walletIbanCode,
  };

  String accountFieldValue(AccountField field) =>
      field.value ??
      switch (field.kind) {
        AccountFieldKind.accountType => walletAccountTypeChecking,
        AccountFieldKind.bankAddress => walletBankAddressValue,
        _ => '',
      };
}
