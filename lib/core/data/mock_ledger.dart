import 'dart:async';

import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/transaction/app_notification.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

class MockLedger {
  MockLedger() {
    _seedWallets();
    _seedTransactions();
    _seedNotifications();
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
    return wallets[currency] ??
        Wallet(currency: currency, balance: Money.zero(currency));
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
      throw const ZlApiException('Insufficient balance in this wallet.');
    }
    putWallet(current.copyWith(balance: next));
  }

  bool hasTransaction(String id) => transactions.any((item) => item.id == id);

  bool hasPaid(String counterparty) {
    return transactions.any((item) => item.type == TransactionType.transfer && item.counterparty == counterparty);
  }

  String nextTransactionId() => 'txn_${_transactionSequence++}';

  String nextReference([DateTime? at]) {
    final date = at ?? DateTime.now();
    final stamp = '${date.year}${_two(date.month)}${_two(date.day)}';
    return 'ZL$stamp${_referenceSequence++}';
  }

  void addTransaction(TransactionRecord record) {
    transactions.insert(0, record);
  }

  void replaceTransaction(TransactionRecord record) {
    final index = transactions.indexWhere((item) => item.id == record.id);
    if (index >= 0) transactions[index] = record;
  }

  void addNotification({
    required String title,
    required String body,
    required NotificationKind kind,
  }) {
    notifications.insert(
      0,
      AppNotification(
        id: 'ntf_${_notificationSequence++}',
        title: title,
        body: body,
        createdAt: DateTime.now(),
        kind: kind,
      ),
    );
  }

  void settleLater(
    String transactionId, {
    Duration after = const Duration(seconds: 8),
  }) {
    Future<void>.delayed(after, () {
      final index = transactions.indexWhere((item) => item.id == transactionId);
      if (index < 0) return;
      final record = transactions[index];
      if (record.status != TransactionStatus.pending) return;
      transactions[index] = record.copyWith(status: TransactionStatus.success);
      addNotification(
        title: 'Transfer delivered',
        body:
            '${record.amount.formatted} to ${record.counterparty} has been delivered.',
        kind: NotificationKind.transaction,
      );
    });
  }

  void _seedWallets() {
    putWallet(
      Wallet(
        currency: Currency.ngn,
        balance: Money(1250000, Currency.ngn),
        accountDetails: const AccountDetails(
          accountName: 'Zolan / Adaeze Okafor',
          bankName: 'Wema Bank',
          accountNumber: '7812345690',
          reference: 'ZLN-ADAEZE-1001',
        ),
      ),
    );
    putWallet(
      Wallet(
        currency: Currency.usd,
        balance: Money(2340.50, Currency.usd),
        accountDetails: const AccountDetails(
          accountName: 'Adaeze Okafor',
          bankName: 'Lead Bank',
          accountNumber: '9812340077',
          routingNumber: '101019644',
          swiftCode: 'LEADUS33',
          reference: 'ZLN-ADAEZE-1001',
        ),
      ),
    );
    putWallet(
      const Wallet(currency: Currency.gbp, balance: Money.zero(Currency.gbp)),
    );
    putWallet(
      const Wallet(currency: Currency.eur, balance: Money.zero(Currency.eur)),
    );
    putWallet(
      Wallet(
        currency: Currency.usdt,
        balance: Money(500, Currency.usdt),
        accountDetails: const AccountDetails(
          accountName: 'Zolan USDT Wallet',
          walletAddress: 'TQn9Y2khDD95hRpJ8vZ3w1ZkP6Hq7sM4bX',
          network: 'Tron (TRC20)',
        ),
      ),
    );
    putWallet(
      Wallet(
        currency: Currency.usdc,
        balance: Money.zero(Currency.usdc),
        accountDetails: const AccountDetails(
          accountName: 'Zolan USDC Wallet',
          walletAddress: '0x71C7656EC7ab88b098defB751B7401B5f6d8976F',
          network: 'Ethereum (ERC20)',
        ),
      ),
    );
  }

  void _seedTransactions() {
    final now = DateTime.now();
    var counter = 0;

    TransactionRecord entry({
      required int daysAgo,
      required int hour,
      required int minute,
      required TransactionType type,
      required TransactionStatus status,
      required Money amount,
      required String counterparty,
      required PaymentChannel channel,
      double fee = 0,
      Money? counterAmount,
      String? note,
    }) {
      counter++;
      final at = DateTime(
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      ).subtract(Duration(days: daysAgo));
      return TransactionRecord(
        id: 'txn_${1000 + counter}',
        type: type,
        status: status,
        amount: amount,
        counterparty: counterparty,
        reference:
            'ZL${at.year}${_two(at.month)}${_two(at.day)}${7000 + counter * 7}',
        fees: Money(fee, amount.currency),
        createdAt: at,
        channel: channel,
        counterAmount: counterAmount,
        note: note,
      );
    }

    Money ngn(double value) => Money(value, Currency.ngn);
    Money usd(double value) => Money(value, Currency.usd);
    Money usdt(double value) => Money(value, Currency.usdt);

    const success = TransactionStatus.success;
    const pending = TransactionStatus.pending;
    const failed = TransactionStatus.failed;
    const bank = PaymentChannel.bank;

    final records = <TransactionRecord>[
      entry(
        daysAgo: 0,
        hour: 14,
        minute: 12,
        type: TransactionType.deposit,
        status: success,
        amount: ngn(250000),
        counterparty: 'GTBank',
        channel: bank,
        note: 'Top up',
      ),
      entry(
        daysAgo: 0,
        hour: 9,
        minute: 5,
        type: TransactionType.transfer,
        status: success,
        amount: ngn(45000),
        counterparty: 'Chinedu Eze',
        channel: bank,
        fee: 50,
        note: 'Rent contribution',
      ),
      entry(
        daysAgo: 0,
        hour: 15,
        minute: 30,
        type: TransactionType.transfer,
        status: pending,
        amount: usd(450),
        counterparty: 'Wang Fang',
        channel: PaymentChannel.wechat,
        fee: 3.6,
        note: 'Sample order deposit',
      ),
      entry(
        daysAgo: 1,
        hour: 18,
        minute: 40,
        type: TransactionType.conversion,
        status: success,
        amount: ngn(650000),
        counterparty: 'Zolan',
        channel: bank,
        fee: 3250,
        counterAmount: usd(420.39),
      ),
      entry(
        daysAgo: 2,
        hour: 11,
        minute: 20,
        type: TransactionType.payment,
        status: success,
        amount: usd(1250),
        counterparty: 'Shenzhen Huaqiang Electronics',
        channel: PaymentChannel.alipay,
        fee: 10,
        note: 'Invoice HQ-20931',
      ),
      entry(
        daysAgo: 3,
        hour: 16,
        minute: 2,
        type: TransactionType.transfer,
        status: success,
        amount: usd(300),
        counterparty: 'Li Wei',
        channel: PaymentChannel.alipay,
        fee: 2.4,
      ),
      entry(
        daysAgo: 4,
        hour: 8,
        minute: 30,
        type: TransactionType.deposit,
        status: success,
        amount: ngn(1000000),
        counterparty: 'Access Bank',
        channel: bank,
      ),
      entry(
        daysAgo: 6,
        hour: 19,
        minute: 45,
        type: TransactionType.withdrawal,
        status: success,
        amount: ngn(80000),
        counterparty: 'Zenith Bank 7721',
        channel: bank,
        fee: 100,
      ),
      entry(
        daysAgo: 7,
        hour: 10,
        minute: 10,
        type: TransactionType.deposit,
        status: success,
        amount: usdt(500),
        counterparty: 'Binance',
        channel: PaymentChannel.crypto,
      ),
      entry(
        daysAgo: 8,
        hour: 12,
        minute: 0,
        type: TransactionType.payment,
        status: success,
        amount: usd(2800),
        counterparty: 'Guangzhou Textile Co.',
        channel: bank,
        fee: 14,
        note: 'Fabric order GZ-4471',
      ),
      entry(
        daysAgo: 9,
        hour: 17,
        minute: 25,
        type: TransactionType.transfer,
        status: failed,
        amount: ngn(30000),
        counterparty: 'Ibrahim Musa',
        channel: bank,
        note: 'Kuda account unavailable',
      ),
      entry(
        daysAgo: 11,
        hour: 9,
        minute: 50,
        type: TransactionType.deposit,
        status: success,
        amount: usd(3000),
        counterparty: 'Shenzhen Brightway Ltd',
        channel: bank,
        note: 'Client settlement',
      ),
      entry(
        daysAgo: 12,
        hour: 20,
        minute: 14,
        type: TransactionType.conversion,
        status: success,
        amount: usd(500),
        counterparty: 'Zolan',
        channel: PaymentChannel.crypto,
        fee: 2.5,
        counterAmount: usdt(497.5),
      ),
      entry(
        daysAgo: 14,
        hour: 14,
        minute: 40,
        type: TransactionType.transfer,
        status: success,
        amount: ngn(75000),
        counterparty: 'Tunde Bakare',
        channel: bank,
        fee: 50,
      ),
      entry(
        daysAgo: 16,
        hour: 11,
        minute: 11,
        type: TransactionType.withdrawal,
        status: success,
        amount: usd(600),
        counterparty: 'Zhang Hua (ICBC)',
        channel: bank,
        fee: 6,
      ),
      entry(
        daysAgo: 18,
        hour: 15,
        minute: 5,
        type: TransactionType.deposit,
        status: success,
        amount: ngn(400000),
        counterparty: 'UBA',
        channel: bank,
      ),
      entry(
        daysAgo: 20,
        hour: 10,
        minute: 30,
        type: TransactionType.payment,
        status: success,
        amount: ngn(15500),
        counterparty: 'Lagos Water Corporation',
        channel: bank,
        fee: 50,
      ),
      entry(
        daysAgo: 23,
        hour: 13,
        minute: 55,
        type: TransactionType.transfer,
        status: success,
        amount: usd(150),
        counterparty: 'Chen Mei',
        channel: bank,
        fee: 1.5,
      ),
      entry(
        daysAgo: 25,
        hour: 18,
        minute: 20,
        type: TransactionType.deposit,
        status: success,
        amount: usd(1850.50),
        counterparty: 'Alibaba Supplier Refund',
        channel: PaymentChannel.alipay,
      ),
      entry(
        daysAgo: 28,
        hour: 9,
        minute: 0,
        type: TransactionType.transfer,
        status: success,
        amount: ngn(200000),
        counterparty: 'Funke Alabi',
        channel: bank,
        fee: 100,
      ),
      entry(
        daysAgo: 31,
        hour: 12,
        minute: 45,
        type: TransactionType.conversion,
        status: success,
        amount: ngn(300000),
        counterparty: 'Zolan',
        channel: bank,
        fee: 1500,
        counterAmount: usd(194.03),
      ),
      entry(
        daysAgo: 34,
        hour: 16,
        minute: 30,
        type: TransactionType.transfer,
        status: failed,
        amount: usd(85),
        counterparty: 'Wang Fang',
        channel: PaymentChannel.wechat,
        note: 'WeChat ID could not be verified',
      ),
      entry(
        daysAgo: 38,
        hour: 10,
        minute: 5,
        type: TransactionType.deposit,
        status: success,
        amount: ngn(650000),
        counterparty: 'First Bank',
        channel: bank,
      ),
      entry(
        daysAgo: 42,
        hour: 14,
        minute: 22,
        type: TransactionType.withdrawal,
        status: success,
        amount: usdt(200),
        counterparty: 'TRC20 wallet TXk3Qe...tB',
        channel: PaymentChannel.crypto,
        fee: 1,
      ),
      entry(
        daysAgo: 47,
        hour: 11,
        minute: 35,
        type: TransactionType.payment,
        status: success,
        amount: usd(920),
        counterparty: 'Shenzhen Huaqiang Electronics',
        channel: PaymentChannel.alipay,
        fee: 7.36,
        note: 'Invoice HQ-19877',
      ),
      entry(
        daysAgo: 52,
        hour: 8,
        minute: 15,
        type: TransactionType.deposit,
        status: success,
        amount: ngn(1500000),
        counterparty: 'GTBank',
        channel: bank,
        note: 'Monthly savings',
      ),
      entry(
        daysAgo: 57,
        hour: 17,
        minute: 0,
        type: TransactionType.transfer,
        status: success,
        amount: ngn(50000),
        counterparty: 'Emeka Nwosu',
        channel: bank,
        fee: 50,
      ),
    ];

    records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    transactions
      ..clear()
      ..addAll(records);
  }

  void _seedNotifications() {
    final now = DateTime.now();
    AppNotification note(
      int id,
      Duration age,
      NotificationKind kind,
      String title,
      String body, {
      bool read = false,
    }) {
      return AppNotification(
        id: 'ntf_$id',
        title: title,
        body: body,
        createdAt: now.subtract(age),
        kind: kind,
        read: read,
      );
    }

    notifications
      ..clear()
      ..addAll([
        note(
          1,
          const Duration(minutes: 22),
          NotificationKind.transaction,
          'Deposit received',
          '₦250,000.00 from GTBank has been added to your Naira wallet.',
        ),
        note(
          2,
          const Duration(hours: 3),
          NotificationKind.transaction,
          'Transfer pending',
          'Your \$450.00 transfer to Wang Fang on WeChat is being processed.',
        ),
        note(
          3,
          const Duration(hours: 20),
          NotificationKind.rate,
          'Naira is moving',
          'USD to NGN is up 1.2% in the last 24 hours. Convert now?',
        ),
        note(
          4,
          const Duration(days: 1, hours: 4),
          NotificationKind.transaction,
          'Conversion complete',
          'You converted ₦650,000.00 to \$420.39.',
        ),
        note(
          5,
          const Duration(days: 2),
          NotificationKind.security,
          'New sign-in detected',
          'We noticed a sign-in from a new device in Lagos, Nigeria.',
          read: true,
        ),
        note(
          6,
          const Duration(days: 3, hours: 6),
          NotificationKind.transaction,
          'Payment sent',
          '\$1,250.00 to Shenzhen Huaqiang Electronics was delivered via Alipay.',
          read: true,
        ),
        note(
          7,
          const Duration(days: 6),
          NotificationKind.promotion,
          'Send to China for less',
          'Enjoy reduced fees on Alipay and WeChat transfers this month.',
          read: true,
        ),
        note(
          8,
          const Duration(days: 9),
          NotificationKind.transaction,
          'Transfer failed',
          'Your ₦30,000.00 transfer to Ibrahim Musa could not be completed.',
          read: true,
        ),
        note(
          9,
          const Duration(days: 20),
          NotificationKind.system,
          'Welcome to Zolan',
          'Verify your identity to unlock higher limits and global accounts.',
          read: true,
        ),
      ]);
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
