import 'package:zolan/l10n/zl_strings.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/home/date_range_option.dart';
import 'package:zolan/model/home/transaction_type_option.dart';
import 'package:zolan/model/wallet/wallet_group.dart';

extension ZlOptionLabels on ZlStrings {
  String dateRangeLabel(DateRangeOption option) => switch (option) {
    DateRangeOption.allTime => transactionsAllTime,
    DateRangeOption.lastWeek => transactionsLastWeek,
    DateRangeOption.lastMonth => transactionsLastMonth,
    DateRangeOption.custom => transactionsCustom,
  };

  String transactionTypeLabel(TransactionTypeOption option) => switch (option) {
    TransactionTypeOption.all => transactionsAllType,
    TransactionTypeOption.conversion => transactionsConversion,
    TransactionTypeOption.withdrawal => transactionsWithdrawal,
    TransactionTypeOption.funding => transactionsFunding,
    TransactionTypeOption.transfer => transactionsTransfer,
    TransactionTypeOption.payment => transactionsPayment,
  };

  String walletAccountActionLabel(Currency currency) => currency.isStablecoin ? walletGetAddress : commonGetAccount;

  String walletGroupLabel(WalletGroup group) => switch (group) {
    WalletGroup.cash => walletCash,
    WalletGroup.stablecoin => walletStablecoin,
  };
}
