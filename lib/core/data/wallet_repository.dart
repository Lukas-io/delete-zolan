import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:get/get.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/payee_repository.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_preview.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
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

  Future<Wallet> createAccountDetails(Currency currency, {String? bvn});

  Future<ConversionQuote> getQuote({
    required Money amount,
    required Currency to,
  });

  Future<PaymentPreview> preview({
    required PaymentRecipient recipient,
    required Money amount,
  });

  Future<TransactionRecord> send({
    required String previewId,
    required TransactionAuth auth,
    required String idempotencyKey,
    String? note,
  });

  Future<TransactionRecord?> transferByKey(String idempotencyKey);

  Future<TransactionRecord> convert({
    required String quoteId,
    required String idempotencyKey,
    TransactionAuth? auth,
  });

  Future<List<ExchangeRate>> getRates({Currency base = Currency.usd});
}

abstract interface class MockDepositSource {
  Future<TransactionRecord> deposit({
    required Money amount,
    PaymentChannel channel = PaymentChannel.bank,
  });
}

class _StoredPreview {
  _StoredPreview(this.preview, this.recipient);

  final PaymentPreview preview;
  final PaymentRecipient recipient;
  String? consumedBy;
}

class _JournalEntry {
  _JournalEntry({
    required this.key,
    required this.requestHash,
    required this.record,
    required this.debits,
    required this.credits,
    required this.visibleAt,
    this.isApplied = true,
  });

  factory _JournalEntry.fromJson(Map<String, dynamic> json) {
    return _JournalEntry(
      key: json['key'] as String,
      requestHash: json['requestHash'] as String,
      record: TransactionRecord.fromJson(
        json['record'] as Map<String, dynamic>,
      ),
      debits: [
        for (final item in json['debits'] as List<dynamic>)
          Money.fromJson(item as Map<String, dynamic>),
      ],
      credits: [
        for (final item in json['credits'] as List<dynamic>)
          Money.fromJson(item as Map<String, dynamic>),
      ],
      visibleAt: DateTime.parse(json['visibleAt'] as String),
      isApplied: false,
    );
  }

  final String key;
  final String requestHash;
  final List<Money> debits;
  final List<Money> credits;
  final DateTime visibleAt;
  TransactionRecord record;
  bool isApplied;

  Map<String, dynamic> toJson() => {
    'key': key,
    'requestHash': requestHash,
    'record': record.toJson(),
    'debits': [for (final item in debits) item.toJson()],
    'credits': [for (final item in credits) item.toJson()],
    'visibleAt': visibleAt.toIso8601String(),
  };
}

class MockWalletRepository implements WalletRepository, MockDepositSource {
  MockWalletRepository(
    this._ledger, {
    Future<bool> Function(String pin)? pinCheck,
    ZlSecureStore? store,
  }) : _verifyPin =
           pinCheck ?? ((pin) => Get.find<SessionRepository>().verifyPin(pin)),
       _store = store ?? ZlSecureStore.instance;

  static const double _conversionFeeRate = 0.005;
  static const Duration _quoteLifetime = Duration(seconds: 60);
  static const Duration _previewLifetime = Duration(minutes: 5);
  static const Duration _commitLag = Duration(seconds: 5);
  static const int _retryAfterSeconds = 30;
  static const String _journalKey = 'zl_mock_money_journal';

  final MockLedger _ledger;
  final Future<bool> Function(String pin) _verifyPin;
  final ZlSecureStore _store;
  final Random _random = Random();
  final Map<String, _StoredPreview> _previews = {};
  final Map<String, ConversionQuote> _quotes = {};
  final Map<String, _JournalEntry> _journal = {};
  final Map<String, Future<TransactionRecord>> _inflight = {};
  Future<void>? _journalLoad;
  int _previewSequence = 100;
  int _quoteSequence = 100;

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
  Future<Wallet> createAccountDetails(Currency currency, {String? bvn}) async {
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
    required Money amount,
    PaymentChannel channel = PaymentChannel.bank,
  }) async {
    await MockLatency.wait();
    if (!amount.isPositive) {
      throw const ZlApiException(StepUpCopy.mockAmountInvalid);
    }
    _ledger.credit(amount);
    final record = TransactionRecord(
      id: _ledger.nextTransactionId(),
      type: TransactionType.deposit,
      status: TransactionStatus.success,
      amount: amount,
      counterparty: _depositSource(channel),
      reference: _ledger.nextReference(),
      fees: Money.zero(amount.currency),
      createdAt: DateTime.now(),
      channel: channel,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: 'Deposit received',
      body:
          '${record.amount.formatted} has been added to your ${amount.currency.name} wallet.',
      kind: NotificationKind.transaction,
    );
    _ledger.notifyChanged();
    return record;
  }

  @override
  Future<ConversionQuote> getQuote({
    required Money amount,
    required Currency to,
  }) async {
    await MockLatency.wait();
    final quote = _quote(amount: amount, to: to);
    _quotes[quote.id] = quote;
    return quote;
  }

  @override
  Future<PaymentPreview> preview({
    required PaymentRecipient recipient,
    required Money amount,
  }) async {
    await MockLatency.wait();
    if (!amount.isPositive) {
      throw const ZlApiException(StepUpCopy.mockAmountInvalid);
    }
    if (recipient.name.trim().isEmpty) {
      throw const ZlApiException(StepUpCopy.mockChooseRecipient);
    }
    _requireChannelEnabled(recipient.channel);
    final payee = MockPayeeRepository.evaluate(
      channel: recipient.channel,
      payout: recipient.payout,
      identifier: recipient.identifier,
      claimedName: recipient.name,
    );
    final fee = _fee(channel: recipient.channel, amount: amount);
    final units = recipient.payout.unitsOf(amount.currency);
    final preview = PaymentPreview(
      id: 'pvw_${_previewSequence++}',
      channel: recipient.channel,
      amount: amount,
      fee: fee,
      total: amount + fee,
      payout: recipient.payout,
      receiveMinor: (amount.amount / units * 100).round(),
      rate: units,
      payeeName: payee.name,
      isPayeeMatch: payee.isMatch,
      expiresAt: DateTime.now().add(_previewLifetime),
      notices: [
        if (!_ledger.hasPaid(payee.name))
          const ServerNotice(
            kind: ServerNoticeKind.firstPayment,
            message: StepUpCopy.mockPreviewFirstPayment,
          ),
        if (MockSwitches.isNewDevice.value)
          const ServerNotice(
            kind: ServerNoticeKind.newDeviceCoolingOff,
            message: StepUpCopy.mockPreviewNewDevice,
          ),
      ],
    );
    _previews[preview.id] = _StoredPreview(preview, recipient);
    return preview;
  }

  @override
  Future<TransactionRecord> send({
    required String previewId,
    required TransactionAuth auth,
    required String idempotencyKey,
    String? note,
  }) async {
    await MockLatency.wait();
    return _once(
      idempotencyKey,
      requestHash: 'transfer|$previewId|${note?.trim() ?? ''}',
      commit: () => _commitTransfer(
        previewId: previewId,
        auth: auth,
        key: idempotencyKey,
        note: note,
      ),
    );
  }

  @override
  Future<TransactionRecord?> transferByKey(String idempotencyKey) async {
    await MockLatency.wait();
    await _loadJournal();
    final entry = _journal[idempotencyKey];
    if (entry == null || DateTime.now().isBefore(entry.visibleAt)) return null;
    return _applied(entry);
  }

  @override
  Future<TransactionRecord> convert({
    required String quoteId,
    required String idempotencyKey,
    TransactionAuth? auth,
  }) async {
    await MockLatency.wait();
    return _once(
      idempotencyKey,
      requestHash: 'conversion|$quoteId',
      commit: () =>
          _commitConversion(quoteId: quoteId, auth: auth, key: idempotencyKey),
    );
  }

  @override
  Future<List<ExchangeRate>> getRates({Currency base = Currency.usd}) async {
    await MockLatency.wait();
    return [
      for (final other in Currency.values)
        if (other != base) _rate(base, other),
    ];
  }

  ConversionQuote _quote({required Money amount, required Currency to}) {
    if (!amount.isPositive) {
      throw const ZlApiException(StepUpCopy.mockAmountInvalid);
    }
    final from = amount.currency;
    if (from == to) {
      throw const ZlApiException(StepUpCopy.mockSameCurrency);
    }
    final rate = from.usdPerUnit / to.usdPerUnit;
    final fee = amount * _conversionFeeRate;
    final received = Money((amount - fee).amount * rate, to);
    return ConversionQuote(
      id: 'qte_${_quoteSequence++}',
      from: amount,
      to: received,
      rate: rate,
      fee: fee,
      expiresAt: DateTime.now().add(_quoteLifetime),
    );
  }

  Money _fee({required PaymentChannel channel, required Money amount}) {
    final (percentage, minimumUsd) = switch (channel) {
      PaymentChannel.bank => (0.005, 0.10),
      PaymentChannel.alipay => (0.008, 0.50),
      PaymentChannel.wechat => (0.008, 0.50),
      PaymentChannel.crypto => (0.002, 0.25),
    };
    final currency = amount.currency;
    final percentMinor = (amount.minor * percentage).round();
    final minimumMinor = Money(
      minimumUsd / currency.usdPerUnit,
      currency,
    ).minor;
    return Money.fromMinor(max(percentMinor, minimumMinor), currency);
  }

  Future<TransactionRecord> _once(
    String key, {
    required String requestHash,
    required Future<_JournalEntry> Function() commit,
  }) async {
    await _loadJournal();
    final known = _journal[key];
    if (known != null) {
      if (known.requestHash != requestHash) {
        throw const ZlApiException(
          StepUpCopy.mockKeyConflict,
          code: ZlErrorCode.idempotencyConflict,
        );
      }
      return _applied(known);
    }
    final running = _inflight[key];
    if (running != null) return running;
    final started = _record(commit);
    _inflight[key] = started;
    try {
      return await started;
    } finally {
      _inflight.remove(key);
    }
  }

  Future<TransactionRecord> _record(
    Future<_JournalEntry> Function() commit,
  ) async {
    final entry = await commit();
    _journal[entry.key] = entry;
    await _persistJournal();
    if (MockSwitches.sendOutcome.value == MockSendOutcome.timeoutAfterCommit) {
      throw const ZlApiException(
        StepUpCopy.mockTimedOut,
        code: ZlErrorCode.timeout,
      );
    }
    return entry.record;
  }

  Future<_JournalEntry> _commitTransfer({
    required String previewId,
    required TransactionAuth auth,
    required String key,
    String? note,
  }) async {
    final stored = _previews[previewId];
    if (stored == null || stored.preview.isExpired) {
      throw const ZlApiException(
        StepUpCopy.mockPreviewMissing,
        code: ZlErrorCode.quoteExpired,
      );
    }
    final preview = stored.preview;
    if (stored.consumedBy != null && stored.consumedBy != key) {
      throw const ZlApiException(
        StepUpCopy.mockKeyConflict,
        code: ZlErrorCode.idempotencyConflict,
      );
    }
    _requireChannelEnabled(preview.channel);
    await _authorise(auth);
    _enforceOutcome();
    final currency = preview.amount.currency;
    if (_ledger.wallet(currency).balance < preview.total) {
      throw const ZlApiException(StepUpCopy.mockInsufficientBalance);
    }
    _ledger.debit(preview.total);
    stored.consumedBy = key;
    final settlesInstantly = preview.channel == PaymentChannel.bank;
    final trimmed = note?.trim() ?? '';
    final record = TransactionRecord(
      id: _ledger.nextTransactionId(),
      type: TransactionType.transfer,
      status: settlesInstantly
          ? TransactionStatus.success
          : TransactionStatus.pending,
      amount: preview.amount,
      counterparty: preview.payeeName,
      reference: _ledger.nextReference(),
      fees: preview.fee,
      createdAt: DateTime.now(),
      channel: preview.channel,
      note: trimmed.isNotEmpty ? trimmed : stored.recipient.fullSubtitle,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: settlesInstantly ? 'Transfer successful' : 'Transfer in progress',
      body:
          '${record.amount.formatted} to ${record.counterparty} via ${preview.channel.label}.',
      kind: NotificationKind.transaction,
    );
    if (!settlesInstantly) _ledger.settleLater(record.id);
    _ledger.notifyChanged();
    return _entry(
      key,
      'transfer|$previewId|$trimmed',
      record,
      debits: [preview.total],
    );
  }

  Future<_JournalEntry> _commitConversion({
    required String quoteId,
    required TransactionAuth? auth,
    required String key,
  }) async {
    final quote = _quotes[quoteId];
    if (quote == null || quote.isExpired) {
      throw const ZlApiException(
        StepUpCopy.mockQuoteMissing,
        code: ZlErrorCode.quoteExpired,
      );
    }
    if (auth == null &&
        MockSwitches.sendOutcome.value == MockSendOutcome.stepUpRequired) {
      throw const ZlApiException(
        StepUpCopy.stepUpAgain,
        code: ZlErrorCode.stepUpRequired,
        details: {
          'methods': ['pin'],
        },
      );
    }
    if (auth != null) await _authorise(auth);
    _enforceOutcome();
    if (_ledger.wallet(quote.from.currency).balance < quote.from) {
      throw const ZlApiException(StepUpCopy.mockConversionInsufficient);
    }
    _ledger.debit(quote.from);
    _ledger.credit(quote.to);
    final record = TransactionRecord(
      id: _ledger.nextTransactionId(),
      type: TransactionType.conversion,
      status: TransactionStatus.success,
      amount: quote.from,
      counterparty: 'Zolan',
      reference: _ledger.nextReference(),
      fees: quote.fee,
      createdAt: DateTime.now(),
      channel: quote.to.currency.isStablecoin
          ? PaymentChannel.crypto
          : PaymentChannel.bank,
      counterAmount: quote.to,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: 'Conversion complete',
      body: 'You converted ${quote.from.formatted} to ${quote.to.formatted}.',
      kind: NotificationKind.transaction,
    );
    _ledger.notifyChanged();
    return _entry(
      key,
      'conversion|$quoteId',
      record,
      debits: [quote.from],
      credits: [quote.to],
    );
  }

  _JournalEntry _entry(
    String key,
    String requestHash,
    TransactionRecord record, {
    List<Money> debits = const [],
    List<Money> credits = const [],
  }) {
    final lags =
        MockSwitches.sendOutcome.value == MockSendOutcome.timeoutAfterCommit;
    return _JournalEntry(
      key: key,
      requestHash: requestHash,
      record: record,
      debits: debits,
      credits: credits,
      visibleAt: DateTime.now().add(lags ? _commitLag : Duration.zero),
    );
  }

  Future<void> _authorise(TransactionAuth auth) async {
    final pin = switch (auth) {
      PinAuth(:final pin) => pin,
    };
    final isCorrect = await _verifyPin(pin);
    if (!isCorrect) {
      throw const ZlApiException(
        StepUpCopy.pinIncorrect,
        code: ZlErrorCode.pinIncorrect,
      );
    }
  }

  void _enforceOutcome() {
    switch (MockSwitches.sendOutcome.value) {
      case MockSendOutcome.fail:
        throw const ZlApiException(StepUpCopy.mockTransferFailed);
      case MockSendOutcome.rateLimited:
        throw const ZlApiException(
          StepUpCopy.mockTransferFailed,
          code: ZlErrorCode.rateLimited,
          details: {'retryAfter': _retryAfterSeconds},
        );
      case MockSendOutcome.limitExceeded:
        throw const ZlApiException(
          StepUpCopy.mockLimitExceeded,
          code: ZlErrorCode.limitExceeded,
        );
      case MockSendOutcome.approve:
      case MockSendOutcome.timeoutAfterCommit:
      case MockSendOutcome.stepUpRequired:
        return;
    }
  }

  void _requireChannelEnabled(PaymentChannel channel) {
    if (MockSwitches.disabledChannels.value.contains(channel)) {
      throw const ZlApiException(
        StepUpCopy.mockChannelDisabled,
        code: ZlErrorCode.channelDisabled,
      );
    }
  }

  Future<TransactionRecord> _applied(_JournalEntry entry) async {
    if (!entry.isApplied) {
      entry.isApplied = true;
      for (final debit in entry.debits) {
        _ledger.debit(debit);
      }
      for (final credit in entry.credits) {
        _ledger.credit(credit);
      }
      entry.record = entry.record.copyWith(id: _ledger.nextTransactionId());
      _ledger.addTransaction(entry.record);
      _ledger.notifyChanged();
      await _persistJournal();
    }
    return entry.record;
  }

  Future<void> _loadJournal() => _journalLoad ??= _readJournal();

  Future<void> _readJournal() async {
    final stored = await _store.read(_journalKey);
    if (stored == null || stored.isEmpty) return;
    try {
      for (final item in jsonDecode(stored) as List<dynamic>) {
        final entry = _JournalEntry.fromJson(item as Map<String, dynamic>);
        _journal.putIfAbsent(entry.key, () => entry);
      }
    } on Object {
      await _store.delete(_journalKey);
    }
  }

  Future<void> _persistJournal() {
    return _store.write(
      _journalKey,
      jsonEncode([for (final entry in _journal.values) entry.toJson()]),
    );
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
}
