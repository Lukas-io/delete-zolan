import 'package:zolan/core/data/mock_crypto_networks.dart';
import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/zl_wire.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_transaction_titles.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/transaction/app_notification.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

abstract final class MockLedgerSeed {
  static List<Wallet> wallets() => [
    Wallet(
      currency: MockCurrencies.ngn,
      balance: ZlWire.money('1250000.00000000', MockCurrencies.ngn),
      accountDetails: const AccountDetails(
        accountName: 'Zolan / Adaeze Okafor',
        bankName: 'Wema Bank',
        accountNumber: '7812345690',
        reference: 'ZLN-ADAEZE-1001',
      ),
    ),
    Wallet(
      currency: MockCurrencies.usd,
      balance: ZlWire.money('2340.50000000', MockCurrencies.usd),
      accountDetails: const AccountDetails(
        accountName: 'Adaeze Okafor',
        bankName: 'Lead Bank',
        accountNumber: '9812340077',
        routingNumber: '101019644',
        swiftCode: 'LEADUS33',
        reference: 'ZLN-ADAEZE-1001',
      ),
    ),
    const Wallet(currency: MockCurrencies.gbp, balance: Money.zero(MockCurrencies.gbp)),
    const Wallet(currency: MockCurrencies.eur, balance: Money.zero(MockCurrencies.eur)),
    Wallet(
      currency: MockCurrencies.usdt,
      balance: ZlWire.money('500.00000000', MockCurrencies.usdt),
      accountDetails: const AccountDetails(
        accountName: 'Zolan USDT Wallet',
        walletAddress: '7QiZKBMTixnrtgdup6xEz621dWYa9vNzaJ1tT13sDfRw',
        network: MockCryptoNetworks.solana,
      ),
    ),
    Wallet(
      currency: MockCurrencies.usdc,
      balance: Money.zero(MockCurrencies.usdc),
      accountDetails: const AccountDetails(
        accountName: 'Zolan USDC Wallet',
        walletAddress: '0x71C7656EC7ab88b098defB751B7401B5f6d8976F',
        network: MockCryptoNetworks.ethereum,
      ),
    ),
  ];

  static List<TransactionRecord> transactions() {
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
      final at = DateTime(now.year, now.month, now.day, hour, minute).subtract(Duration(days: daysAgo));
      return MockLedger.record(
        id: 'txn_${1000 + counter}',
        type: type,
        status: status,
        amount: amount,
        counterparty: counterparty,
        reference: 'ZL${MockLedger.referenceStamp(at)}${7000 + counter * 7}',
        fees: Money(fee, amount.currency),
        createdAt: at,
        channel: channel,
        counterAmount: counterAmount,
        note: note,
      );
    }

    Money ngn(double value) => Money(value, MockCurrencies.ngn);
    Money usd(double value) => Money(value, MockCurrencies.usd);
    Money usdt(double value) => Money(value, MockCurrencies.usdt);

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
    return records;
  }

  static List<AppNotification> notifications(List<TransactionRecord> transactions) {
    final now = DateTime.now();

    AppNotification about(int id, TransactionType type) {
      final record = transactions.firstWhere((item) => item.type == type);
      return AppNotification(
        id: 'ntf_$id',
        title: ZlL10n.strings.transactionTitle(record),
        createdAt: record.createdAt,
        kind: NotificationKind.transaction,
        transactionId: record.id,
      );
    }

    AppNotification event(int id, Duration age, NotificationKind kind, String title) {
      return AppNotification(id: 'ntf_$id', title: title, createdAt: now.subtract(age), kind: kind, read: true);
    }

    return [
      about(1, TransactionType.deposit),
      about(2, TransactionType.transfer),
      about(3, TransactionType.conversion),
      event(4, const Duration(hours: 20), NotificationKind.rate, 'USD to NGN is up 1.2%'),
      event(5, const Duration(days: 2), NotificationKind.signIn, 'New sign-in'),
      event(6, const Duration(days: 9), NotificationKind.verified, 'Identity verified'),
    ];
  }
}
