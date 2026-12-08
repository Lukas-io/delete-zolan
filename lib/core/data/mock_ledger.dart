import 'dart:async';

import 'package:zolan/core/data/mock_messages.dart';
import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/mock_ledger_seed.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/transaction/app_notification.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

class MockLedger {
  MockLedger() {
    seedPersonal();
  }

  final Map<Currency, Wallet> wallets = {};
  final List<TransactionRecord> transactions = [];
  final List<AppNotification> notifications = [];

  final StreamController<void> _changes = StreamController<void>.broadcast();

  int _transactionSequence = 2000;
  int _notificationSequence = 500;
  int _referenceSequence = 7400;

  Stream<void> get changes => _changes.stream;

  void notifyChanged() => _changes.add(null);

  Wallet wallet(Currency currency) {
    return wallets[currency] ?? Wallet(currency: currency, balance: Money.zero(currency));
  }

  void putWallet(Wallet wallet) {
    wallets[wallet.currency] = wallet;
  }

  void credit(Money amount) {
    final current = wallet(amount.currency);
    putWallet(current.copyWith(balance: current.balance + amount));
  }

  void debit(Money amount) {
    final current = wallet(amount.currency);
    final next = current.balance - amount;
    if (next.isNegative) {
      throw const ZlApiException(MockMessages.walletInsufficient);
    }
    putWallet(current.copyWith(balance: next));
  }

  bool hasPaid(String counterparty) {
    return transactions.any((item) => item.type == TransactionType.transfer && item.counterparty == counterparty);
  }

  String nextTransactionId() => 'txn_${_transactionSequence++}';

  String nextReference([DateTime? at]) {
    final date = at ?? DateTime.now();
    return 'ZL${referenceStamp(date)}${_referenceSequence++}';
  }

  void addTransaction(TransactionRecord record) {
    transactions.insert(0, record);
  }

  void addNotification({required String title, required NotificationKind kind, String? transactionId}) {
    notifications.insert(
      0,
      AppNotification(
        id: 'ntf_${_notificationSequence++}',
        title: title,
        createdAt: DateTime.now(),
        kind: kind,
        transactionId: transactionId,
      ),
    );
  }

  void settleLater(String transactionId, {Duration after = const Duration(seconds: 8)}) {
    Future<void>.delayed(after, () {
      final index = transactions.indexWhere((item) => item.id == transactionId);
      if (index < 0) return;
      final record = transactions[index];
      if (record.status != TransactionStatus.pending) return;
      transactions[index] = record.copyWith(status: TransactionStatus.success);
    });
  }

  void seedPersonal() {
    MockLedgerSeed.wallets().forEach(putWallet);
    transactions
      ..clear()
      ..addAll(MockLedgerSeed.transactions());
    notifications
      ..clear()
      ..addAll(MockLedgerSeed.notifications(transactions));
  }

  void seedBusiness() {
    MockLedgerSeed.wallets().forEach(putWallet);
    for (final wallet in List<Wallet>.of(wallets.values)) {
      final isStablecoin = wallet.currency.isStablecoin;
      wallets[wallet.currency] = Wallet(
        currency: wallet.currency,
        balance: Money.zero(wallet.currency),
        accountDetails: isStablecoin ? wallet.accountDetails : null,
      );
    }
    transactions.clear();
    notifications.clear();
    notifyChanged();
  }

  void provisionNgnAccount({required String holder, required String reference}) {
    putWallet(
      wallet(MockCurrencies.ngn).copyWith(
        accountDetails: AccountDetails(
          accountName: 'Zolan / $holder',
          bankName: 'Wema Bank',
          accountNumber: '7812345690',
          reference: reference,
        ),
      ),
    );
    addNotification(title: MockMessages.ngnAccountCreated, kind: NotificationKind.accountReady);
    notifyChanged();
  }

  static TransactionRecord record({
    required String id,
    required TransactionType type,
    required TransactionStatus status,
    required Money amount,
    required String counterparty,
    required String reference,
    required Money fees,
    required DateTime createdAt,
    required PaymentChannel channel,
    Money? counterAmount,
    String? note,
  }) {
    final isCredit = type == TransactionType.deposit;
    return TransactionRecord(
      id: id,
      type: type,
      status: status,
      amount: amount,
      direction: isCredit ? TransactionDirection.credit : TransactionDirection.debit,
      total: isCredit ? amount : amount + fees,
      counterparty: counterparty,
      reference: reference,
      fees: fees,
      createdAt: createdAt,
      channel: channel,
      counterAmount: counterAmount,
      note: note,
    );
  }

  static String referenceStamp(DateTime date) => '${date.year}${_two(date.month)}${_two(date.day)}';

  static String _two(int value) => value.toString().padLeft(2, '0');
}
