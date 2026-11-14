import 'dart:async';
import 'dart:math';

import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/transaction/app_notification.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/quote.dart';
import 'package:zolan/model/wallet/rate.dart';
import 'package:zolan/model/wallet/wallet.dart';

abstract interface class WalletRepository {
  Stream<void> get changes;

  Future<List<Wallet>> getWallets();

  Future<Wallet> getWallet(Currency currency);

  Future<Money> getTotalBalanceUsd();

  Future<Wallet> createAccountDetails(Currency currency);

  Future<TransactionRecord> deposit({
    required Currency currency,
    required double amount,
    PaymentChannel channel = PaymentChannel.bank,
  });

  Future<ConversionQuote> getQuote({
    required Currency from,
    required Currency to,
    required double amount,
  });

  Future<TransactionRecord> convert({
    required Currency from,
    required Currency to,
    required double amount,
  });

  Future<TransactionRecord> send({
    required Beneficiary? beneficiary,
    required PaymentChannel channel,
    String? recipientName,
    String? recipientDetail,
    required double amount,
    required Currency currency,
    String? note,
  });

  Future<List<ExchangeRate>> getRates({Currency base = Currency.usd});

  Future<double> estimateFee({
    required PaymentChannel channel,
    required double amount,
    required Currency currency,
  });
}

class MockWalletRepository implements WalletRepository {
  MockWalletRepository(this._ledger);

  static const double _conversionFeeRate = 0.005;
  static const Duration _quoteLifetime = Duration(seconds: 60);

  final MockLedger _ledger;
  final Random _random = Random();

  @override
  Stream<void> get changes => _ledger.changes;

  @override
  Future<List<Wallet>> getWallets() async {
    await MockLatency.wait();
    return [for (final currency in Currency.values) _ledger.wallet(currency)];
  }

  @override
  Future<Wallet> getWallet(Currency currency) async {
    await MockLatency.wait();
    return _ledger.wallet(currency);
  }

  @override
  Future<Money> getTotalBalanceUsd() async {
    await MockLatency.wait();
    var total = const Money.zero(Currency.usd);
    for (final currency in Currency.values) {
      total += _ledger.wallet(currency).balance.convertTo(Currency.usd);
    }
    return total;
  }

  @override
  Future<Wallet> createAccountDetails(Currency currency) async {
    await MockLatency.wait();
    final current = _ledger.wallet(currency);
    if (current.hasAccount) return current;
    final created = current.copyWith(accountDetails: _buildDetails(currency));
    _ledger.putWallet(created);
    _ledger.addNotification(
      title: '${currency.code} account ready',
      body: 'Your ${currency.name} account details are ready to receive funds.',
      kind: NotificationKind.system,
    );
    return created;
  }

  @override
  Future<TransactionRecord> deposit({
    required Currency currency,
    required double amount,
    PaymentChannel channel = PaymentChannel.bank,
  }) async {
    await MockLatency.wait();
    if (amount <= 0) {
      throw const ZlApiException('Enter an amount greater than zero.');
    }
    _ledger.credit(currency, amount);
    final record = TransactionRecord(
      id: _ledger.nextTransactionId(),
      type: TransactionType.deposit,
      status: TransactionStatus.success,
      amount: Money(amount, currency),
      counterparty: _depositSource(channel),
      reference: _ledger.nextReference(),
      fees: Money.zero(currency),
      createdAt: DateTime.now(),
      channel: channel,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: 'Deposit received',
      body:
          '${record.amount.formatted} has been added to your ${currency.name} wallet.',
      kind: NotificationKind.transaction,
    );
    _ledger.notifyChanged();
    return record;
  }

  @override
  Future<ConversionQuote> getQuote({
    required Currency from,
    required Currency to,
    required double amount,
  }) async {
    await MockLatency.wait();
    return _quote(from: from, to: to, amount: amount);
  }

  @override
  Future<TransactionRecord> convert({
    required Currency from,
    required Currency to,
    required double amount,
  }) async {
    await MockLatency.wait();
    final quote = _quote(from: from, to: to, amount: amount);
    if (_ledger.wallet(from).balance.amount < amount) {
      throw ZlApiException(
        'Insufficient ${from.code} balance for this conversion.',
      );
    }
    _ledger.debit(from, amount);
    _ledger.credit(to, quote.to.amount);
    final record = TransactionRecord(
      id: _ledger.nextTransactionId(),
      type: TransactionType.conversion,
      status: TransactionStatus.success,
      amount: quote.from,
      counterparty: 'Zolan',
      reference: _ledger.nextReference(),
      fees: quote.fee,
      createdAt: DateTime.now(),
      channel: to.isStablecoin ? PaymentChannel.crypto : PaymentChannel.bank,
      counterAmount: quote.to,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: 'Conversion complete',
      body: 'You converted ${quote.from.formatted} to ${quote.to.formatted}.',
      kind: NotificationKind.transaction,
    );
    _ledger.notifyChanged();
    return record;
  }

  @override
  Future<TransactionRecord> send({
    required Beneficiary? beneficiary,
    required PaymentChannel channel,
    String? recipientName,
    String? recipientDetail,
    required double amount,
    required Currency currency,
    String? note,
  }) async {
    await MockLatency.wait();
    if (amount <= 0) {
      throw const ZlApiException('Enter an amount greater than zero.');
    }
    final name = beneficiary?.name ?? recipientName;
    if (name == null || name.trim().isEmpty) {
      throw const ZlApiException('Choose who you are sending to.');
    }
    final fee = _fee(channel: channel, amount: amount, currency: currency);
    if (_ledger.wallet(currency).balance.amount < amount + fee) {
      throw ZlApiException(
        'Insufficient ${currency.code} balance for this transfer.',
      );
    }
    _ledger.debit(currency, amount + fee);
    final settlesInstantly = channel == PaymentChannel.bank;
    final record = TransactionRecord(
      id: _ledger.nextTransactionId(),
      type: TransactionType.transfer,
      status: settlesInstantly
          ? TransactionStatus.success
          : TransactionStatus.pending,
      amount: Money(amount, currency),
      counterparty: name.trim(),
      reference: _ledger.nextReference(),
      fees: Money(fee, currency),
      createdAt: DateTime.now(),
      channel: channel,
      note: note != null && note.trim().isNotEmpty
          ? note.trim()
          : recipientDetail,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: settlesInstantly ? 'Transfer successful' : 'Transfer in progress',
      body:
          '${record.amount.formatted} to ${record.counterparty} via ${channel.label}.',
      kind: NotificationKind.transaction,
    );
    if (!settlesInstantly) _ledger.settleLater(record.id);
    _ledger.notifyChanged();
    return record;
  }

  @override
  Future<List<ExchangeRate>> getRates({Currency base = Currency.usd}) async {
    await MockLatency.wait();
    return [
      for (final other in Currency.values)
        if (other != base) _rate(base, other),
    ];
  }

  @override
  Future<double> estimateFee({
    required PaymentChannel channel,
    required double amount,
    required Currency currency,
  }) async {
    await MockLatency.wait();
    return _fee(channel: channel, amount: amount, currency: currency);
  }

  ConversionQuote _quote({
    required Currency from,
    required Currency to,
    required double amount,
  }) {
    if (amount <= 0) {
      throw const ZlApiException('Enter an amount greater than zero.');
    }
    if (from == to) {
      throw const ZlApiException('Choose two different currencies.');
    }
    final rate = from.usdPerUnit / to.usdPerUnit;
    final fee = _round(amount * _conversionFeeRate);
    final received = _round((amount - fee) * rate);
    return ConversionQuote(
      from: Money(amount, from),
      to: Money(received, to),
      rate: rate,
      fee: Money(fee, from),
      expiresAt: DateTime.now().add(_quoteLifetime),
    );
  }

  double _fee({
    required PaymentChannel channel,
    required double amount,
    required Currency currency,
  }) {
    final (percentage, minimumUsd) = switch (channel) {
      PaymentChannel.bank => (0.005, 0.10),
      PaymentChannel.alipay => (0.008, 0.50),
      PaymentChannel.wechat => (0.008, 0.50),
      PaymentChannel.crypto => (0.002, 0.25),
    };
    final minimum = minimumUsd / currency.usdPerUnit;
    return _round(max(amount * percentage, minimum));
  }

  ExchangeRate _rate(Currency base, Currency other) {
    final rate = base.usdPerUnit / other.usdPerUnit;
    final seed = base.index * 31 + other.index * 7 + DateTime.now().day;
    final generator = Random(seed);
    final change = ((generator.nextDouble() - 0.5) * 3.2);
    final points = <double>[];
    var value = rate / (1 + change / 100);
    final step = (rate - value) / 23;
    for (var index = 0; index < 24; index++) {
      final noise = (generator.nextDouble() - 0.5) * rate * 0.006;
      points.add(index == 23 ? rate : value + noise);
      value += step;
    }
    final stable = base.isStablecoin || other.isStablecoin;
    final bothDollar = base.usdPerUnit == 1.0 && other.usdPerUnit == 1.0;
    return ExchangeRate(
      from: base,
      to: other,
      rate: rate,
      change24h: bothDollar
          ? 0.0
          : double.parse((stable ? change / 4 : change).toStringAsFixed(2)),
      sparkline: bothDollar ? List<double>.filled(24, rate) : points,
    );
  }

  AccountDetails _buildDetails(Currency currency) {
    if (currency.isStablecoin) {
      return AccountDetails(
        accountName: 'Zolan ${currency.code} Wallet',
        walletAddress: '0x${_hex(40)}',
        network: 'Ethereum (ERC20)',
      );
    }
    switch (currency) {
      case Currency.gbp:
        return AccountDetails(
          accountName: 'Adaeze Okafor',
          bankName: 'ClearBank Ltd',
          accountNumber: _digits(8),
          routingNumber: '04-00-75',
          swiftCode: 'CLRBGB22',
          reference: 'ZLN-ADAEZE-1001',
        );
      case Currency.eur:
        return AccountDetails(
          accountName: 'Adaeze Okafor',
          bankName: 'Zolan EU Partner Bank',
          accountNumber: 'LT${_digits(2)}3250${_digits(12)}',
          swiftCode: 'LHVBLT22',
          reference: 'ZLN-ADAEZE-1001',
        );
      default:
        return AccountDetails(
          accountName: 'Zolan / Adaeze Okafor',
          bankName: 'Wema Bank',
          accountNumber: _digits(10),
          reference: 'ZLN-ADAEZE-1001',
        );
    }
  }

  String _depositSource(PaymentChannel channel) {
    switch (channel) {
      case PaymentChannel.bank:
        return 'Bank transfer';
      case PaymentChannel.alipay:
        return 'Alipay';
      case PaymentChannel.wechat:
        return 'WeChat Pay';
      case PaymentChannel.crypto:
        return 'External wallet';
    }
  }

  String _digits(int length) {
    return List<int>.generate(length, (_) => _random.nextInt(10)).join();
  }

  String _hex(int length) {
    const alphabet = '0123456789abcdef';
    return List<String>.generate(
      length,
      (_) => alphabet[_random.nextInt(16)],
    ).join();
  }

  double _round(double value) => double.parse(value.toStringAsFixed(2));
}
