import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

class HomeSnapshot {
  const HomeSnapshot({
    required this.total,
    required this.wallets,
    required this.recent,
    required this.unreadCount,
  });

  final Money total;
  final List<Wallet> wallets;
  final List<TransactionRecord> recent;
  final int unreadCount;
}
