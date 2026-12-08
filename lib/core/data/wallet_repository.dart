import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/copy/transactions_copy.dart';
import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/mock_copy.dart';
import 'package:zolan/core/data/mock_crypto_networks.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/mock_rates.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/mock_wallet_policy.dart';
import 'package:zolan/core/data/payee_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/data/zl_wire.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_preview.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/transaction/app_notification.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/account_terms.dart';
import 'package:zolan/model/wallet/bank_account.dart';
import 'package:zolan/model/wallet/deposit_info.dart';
import 'package:zolan/model/wallet/quote.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/model/wallet/withdraw_terms.dart';

abstract interface class WalletRepository {
  Stream<void> get changes;

  Future<List<Currency>> getCurrencies();

  Future<List<Wallet>> getWallets();

  Future<Wallet> getWallet(Currency currency);

  Future<Money> getTotalBalanceUsd();

  Future<Wallet> requestAccount(Currency currency, {bool consent = false, CryptoNetwork? network, String? type});

  Future<Map<Currency, AccountTerms>> getAccountTerms();

  Future<DepositInfo> getDepositInfo(Currency currency, {CryptoNetwork? network});

  Future<bool> isFirstDepositFree();

  Future<WithdrawTerms> getWithdrawTerms(Currency currency, {Money? amount});

  Future<TransactionRecord?> checkForDeposit(Currency currency);

  Future<ConversionQuote> getQuote({required Money amount, required Currency to});

  Future<PaymentPreview> preview({required PaymentRecipient recipient, required Money amount});

  Future<TransactionRecord> send({
    required String previewId,
    required TransactionAuth auth,
    required String idempotencyKey,
    String? note,
  });

  Future<TransactionRecord?> transferByKey(String idempotencyKey);

  Future<TransactionRecord> convert({required String quoteId, required String idempotencyKey, TransactionAuth? auth});

  Future<TransactionRecord> withdraw({
    required Money amount,
    required BankAccount account,
    required String idempotencyKey,
    TransactionAuth? auth,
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
      record: TransactionRecord.fromJson(json['record'] as Map<String, dynamic>),
      debits: [for (final item in json['debits'] as List<dynamic>) Money.fromJson(item as Map<String, dynamic>)],
      credits: [for (final item in json['credits'] as List<dynamic>) Money.fromJson(item as Map<String, dynamic>)],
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

class MockWalletRepository implements WalletRepository {
  MockWalletRepository(this._ledger, this._accounts, this._verifyPin, {ZlSecureStore? store})
    : _store = store ?? ZlSecureStore.instance;

  static const Duration _quoteLifetime = Duration(minutes: 30);
  static const Duration _previewLifetime = Duration(minutes: 5);
  static const Duration _commitLag = Duration(seconds: 5);
  static const int _retryAfterSeconds = 30;
  static const String _journalKey = 'zl_mock_money_journal';

  final MockLedger _ledger;
  final MockAccountStore _accounts;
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
  // TODO(api): GAPS S66
  Future<List<Currency>> getCurrencies() async => MockCurrencies.all;

  @override
  Future<List<Wallet>> getWallets() async {
    await MockLatency.wait(MockCall.list);
    return [for (final currency in MockCurrencies.all) _priced(_ledger.wallet(currency))];
  }

  @override
  Future<Wallet> getWallet(Currency currency) async {
    await MockLatency.wait();
    return _priced(_ledger.wallet(currency));
  }

  @override
  Future<Money> getTotalBalanceUsd() async {
    await MockLatency.wait();
    var total = 0.0;
    for (final currency in MockCurrencies.all) {
      total += MockRates.usdOf(_ledger.wallet(currency).balance);
    }
    return Money(total, MockCurrencies.usd);
  }

  @override
  Future<Wallet> requestAccount(Currency currency, {bool consent = false, CryptoNetwork? network, String? type}) async {
    await MockLatency.wait(MockCall.action);
    final current = _ledger.wallet(currency);
    if (current.hasAccount) return _priced(current);
    _requireAccountAllowed(currency, consent: consent, type: type);
    final created = current.copyWith(accountDetails: _buildDetails(currency, network));
    _ledger.putWallet(created);
    _ledger.addNotification(title: '${currency.code} account ready', kind: NotificationKind.accountReady);
    return _priced(created);
  }

  @override
  Future<Map<Currency, AccountTerms>> getAccountTerms() async {
    // TODO(api): GAPS S36, no endpoint serves account types, fees or availability
    await MockLatency.wait();
    return {
      for (final currency in MockCurrencies.all)
        currency: switch (currency) {
          MockCurrencies.usd => AccountTerms(
            types: MockWalletPolicy.usdAccountTypes,
            maintenanceFee: Money(MockWalletPolicy.usdMaintenanceFee, MockCurrencies.usd),
            minFeePercent: MockWalletPolicy.usdMinFeePercent,
            maxFeePercent: MockWalletPolicy.usdMaxFeePercent,
            isAvailable: !MockSwitches.usdAccountComingSoon.value,
          ),
          _ => const AccountTerms(),
        },
    };
  }

  @override
  Future<DepositInfo> getDepositInfo(Currency currency, {CryptoNetwork? network}) async {
    // TODO(api): GAPS S35, no endpoint serves the networks, the address per network or the deposit terms
    await MockLatency.wait();
    final stored = _ledger.wallet(currency).accountDetails;
    final chosen = network ?? stored?.network ?? MockCryptoNetworks.deposit.first;
    final storedAddress = stored?.network == chosen ? stored?.walletAddress : null;
    return DepositInfo(
      network: chosen,
      networks: MockCryptoNetworks.deposit,
      address: MockSwitches.depositAddressOf(storedAddress ?? _addressOn(currency, chosen)),
      minimumDeposit: Money(MockWalletPolicy.minimumDepositUsd, MockCurrencies.usd),
      feePercent: 0,
      rate: Money(MockRates.usdOf(Money(1, currency)), MockCurrencies.usd),
      maxSeconds: MockWalletPolicy.depositMaxSeconds,
    );
  }

  @override
  Future<WithdrawTerms> getWithdrawTerms(Currency currency, {Money? amount}) async {
    // TODO(api): GAPS S39 and S67, no endpoint serves the withdrawal arrival time, fee or whether the balance covers the amount
    await MockLatency.wait();
    return WithdrawTerms(
      minBusinessDays: 1,
      maxBusinessDays: 2,
      isSufficient: amount == null || _ledger.wallet(currency).balance >= amount,
    );
  }

  @override
  Future<bool> isFirstDepositFree() async {
    // TODO(api): GAPS S37, no endpoint says whether the first deposit is free
    await MockLatency.wait();
    return _accounts.user.canMoveMoney && !_ledger.transactions.any((item) => item.type == TransactionType.deposit);
  }

  @override
  Future<TransactionRecord?> checkForDeposit(Currency currency) async {
    await MockLatency.wait(MockCall.action);
    // TODO(api): deposits arrive by webhook, the real call reads the new transaction and balance
    final major = currency == MockCurrencies.ngn ? MockWalletPolicy.mockNgnDeposit : MockWalletPolicy.mockDeposit;
    final amount = Money(major.toDouble(), currency);
    _ledger.credit(amount);
    final record = MockLedger.record(
      id: _ledger.nextTransactionId(),
      type: TransactionType.deposit,
      status: TransactionStatus.success,
      amount: amount,
      counterparty: _depositSource(PaymentChannel.bank),
      reference: _ledger.nextReference(),
      fees: Money.zero(currency),
      createdAt: DateTime.now(),
      channel: PaymentChannel.bank,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: TransactionsCopy.titleOf(record),
      kind: NotificationKind.transaction,
      transactionId: record.id,
    );
    _ledger.notifyChanged();
    return record;
  }

  @override
  Future<ConversionQuote> getQuote({required Money amount, required Currency to}) async {
    await MockLatency.wait();
    final quote = _quote(amount: amount, to: to);
    _quotes[quote.quoteId] = quote;
    return quote;
  }

  @override
  Future<PaymentPreview> preview({required PaymentRecipient recipient, required Money amount}) async {
    await MockLatency.wait();
    if (!amount.isPositive) {
      throw const ZlApiException(MockCopy.amountInvalid);
    }
    if (recipient.name.trim().isEmpty) {
      throw const ZlApiException(MockCopy.chooseRecipient);
    }
    _requireChannelEnabled(recipient.channel);
    final payee = MockPayeeRepository.evaluate(
      channel: recipient.channel,
      payout: recipient.payout,
      identifier: recipient.identifier,
      claimedName: recipient.name,
    );
    final fee = _fee(channel: recipient.channel, amount: amount);
    final units = MockRates.sendUnitsPerPayout(amount.currency, recipient.payout);
    final preview = PaymentPreview(
      id: 'pvw_${_previewSequence++}',
      channel: recipient.channel,
      amount: amount,
      fee: fee,
      total: amount + fee,
      payout: recipient.payout,
      receiveMinor: (amount.amount / units * pow(10, recipient.payout.decimals)).round(),
      rate: units,
      payeeName: payee.name,
      isPayeeMatch: payee.isMatch,
      expiresAt: DateTime.now().add(_previewLifetime),
      isSufficient: _ledger.wallet(amount.currency).balance >= amount + fee,
      proofMethods: const {ZlStepUp.pinMethod},
      notices: [
        if (!_ledger.hasPaid(payee.name))
          const ServerNotice(kind: ServerNoticeKind.firstPayment, message: MockCopy.previewFirstPayment),
        if (MockSwitches.isNewDevice.value)
          const ServerNotice(kind: ServerNoticeKind.newDeviceCoolingOff, message: MockCopy.previewNewDevice),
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
    await MockLatency.wait(MockCall.action);
    return _once(
      idempotencyKey,
      requestHash: 'transfer|$previewId|${note?.trim() ?? ''}',
      commit: () => _commitTransfer(previewId: previewId, auth: auth, key: idempotencyKey, note: note),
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
    await MockLatency.wait(MockCall.action);
    return _once(
      idempotencyKey,
      requestHash: 'conversion|$quoteId',
      commit: () => _commitConversion(quoteId: quoteId, auth: auth, key: idempotencyKey),
    );
  }

  @override
  Future<TransactionRecord> withdraw({
    required Money amount,
    required BankAccount account,
    required String idempotencyKey,
    TransactionAuth? auth,
  }) async {
    // TODO(api): there is no withdraw endpoint, nearest are POST /transfer/quote and POST /transfer (BACKEND-MAP issue 3, M3, draft 31)
    await MockLatency.wait(MockCall.action);
    return _once(
      idempotencyKey,
      requestHash: 'withdrawal|${account.id}|${amount.currency.code}|${amount.minor}',
      commit: () => _commitWithdrawal(amount: amount, account: account, auth: auth, key: idempotencyKey),
    );
  }

  ConversionQuote _quote({required Money amount, required Currency to}) {
    if (!amount.isPositive) {
      throw const ZlApiException(MockCopy.amountInvalid);
    }
    final from = amount.currency;
    if (from == to) {
      throw const ZlApiException(MockCopy.sameCurrency);
    }
    // TODO(api): the server converts NGN and CNY only, every other pair answers 400 Unsupported currency pair
    final rate = MockRates.between(from, to);
    // TODO(api): what totalAmount and netFromAmount mean with a non zero fee is unproven, every logged quote had a zero fee
    final fee = amount * MockWalletPolicy.conversionFeeRate;
    final net = amount - fee;
    return ZlWire.quote({
      'quoteId': 'qte_${_quoteSequence++}',
      'from': from.code,
      'to': to.code,
      'fromAmount': ZlWire.amount(amount),
      'feeAmount': ZlWire.amount(fee),
      'totalAmount': ZlWire.amount(amount),
      'netFromAmount': ZlWire.amount(net),
      'toAmount': ZlWire.amount(Money(net.amount * rate, to)),
      'rate': rate.toStringAsFixed(ZlWire.apiDecimals),
      'expiresAt': DateTime.now().add(_quoteLifetime).toUtc().toIso8601String(),
      'isSufficient': _ledger.wallet(from).balance >= amount,
    });
  }

  Money _fee({required PaymentChannel channel, required Money amount}) {
    final policy = MockWalletPolicy.channelFees[channel]!;
    final currency = amount.currency;
    final percentMinor = (amount.minor * policy.percentage).round();
    final minimumMinor = MockRates.fromUsd(policy.minimumUsd, currency).minor;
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
        throw const ZlApiException(MockCopy.keyConflict, code: ZlErrorCode.idempotencyConflict);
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

  Future<TransactionRecord> _record(Future<_JournalEntry> Function() commit) async {
    final entry = await commit();
    _journal[entry.key] = entry;
    await _persistJournal();
    if (MockSwitches.sendOutcome.value == MockSendOutcome.timeoutAfterCommit) {
      throw const ZlApiException(MockCopy.timedOut, code: ZlErrorCode.timeout);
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
      throw const ZlApiException(MockCopy.previewMissing, code: ZlErrorCode.quoteExpired);
    }
    final preview = stored.preview;
    if (stored.consumedBy != null && stored.consumedBy != key) {
      throw const ZlApiException(MockCopy.keyConflict, code: ZlErrorCode.idempotencyConflict);
    }
    _requireChannelEnabled(preview.channel);
    await _authorise(auth);
    _enforceOutcome();
    final currency = preview.amount.currency;
    if (_ledger.wallet(currency).balance < preview.total) {
      throw const ZlApiException(MockCopy.insufficientBalance);
    }
    _ledger.debit(preview.total);
    stored.consumedBy = key;
    final settlesInstantly = preview.channel == PaymentChannel.bank;
    final trimmed = note?.trim() ?? '';
    final record = MockLedger.record(
      id: _ledger.nextTransactionId(),
      type: TransactionType.transfer,
      status: settlesInstantly ? TransactionStatus.success : TransactionStatus.pending,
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
      title: TransactionsCopy.titleOf(record),
      kind: NotificationKind.transaction,
      transactionId: record.id,
    );
    if (!settlesInstantly) _ledger.settleLater(record.id);
    _ledger.notifyChanged();
    return _entry(key, 'transfer|$previewId|$trimmed', record, debits: [preview.total]);
  }

  Future<_JournalEntry> _commitConversion({
    required String quoteId,
    required TransactionAuth? auth,
    required String key,
  }) async {
    final quote = _quotes[quoteId];
    if (quote == null || quote.isExpired) {
      throw const ZlApiException(MockCopy.quoteMissing, code: ZlErrorCode.quoteExpired);
    }
    if (auth == null && MockSwitches.sendOutcome.value == MockSendOutcome.stepUpRequired) {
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
    if (_ledger.wallet(quote.from).balance < quote.totalAmount) {
      throw const ZlApiException(MockCopy.conversionInsufficient);
    }
    _ledger.debit(quote.totalAmount);
    _ledger.credit(quote.toAmount);
    final record = MockLedger.record(
      id: _ledger.nextTransactionId(),
      type: TransactionType.conversion,
      status: TransactionStatus.success,
      amount: quote.fromAmount,
      counterparty: 'Zolan',
      reference: _ledger.nextReference(),
      fees: quote.feeAmount,
      createdAt: DateTime.now(),
      channel: quote.to.isStablecoin ? PaymentChannel.crypto : PaymentChannel.bank,
      counterAmount: quote.toAmount,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: TransactionsCopy.titleOf(record),
      kind: NotificationKind.transaction,
      transactionId: record.id,
    );
    _ledger.notifyChanged();
    return _entry(key, 'conversion|$quoteId', record, debits: [quote.totalAmount], credits: [quote.toAmount]);
  }

  Future<_JournalEntry> _commitWithdrawal({
    required Money amount,
    required BankAccount account,
    required TransactionAuth? auth,
    required String key,
  }) async {
    if (!amount.isPositive) {
      throw const ZlApiException(MockCopy.amountInvalid);
    }
    if (auth == null && MockSwitches.sendOutcome.value == MockSendOutcome.stepUpRequired) {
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
    final fee = Money.zero(amount.currency);
    final total = amount + fee;
    if (_ledger.wallet(amount.currency).balance < total) {
      throw const ZlApiException(MockCopy.insufficientBalance);
    }
    _ledger.debit(total);
    final record = MockLedger.record(
      id: _ledger.nextTransactionId(),
      type: TransactionType.withdrawal,
      status: TransactionStatus.success,
      amount: amount,
      counterparty: account.counterparty,
      reference: _ledger.nextReference(),
      fees: fee,
      createdAt: DateTime.now(),
      channel: PaymentChannel.bank,
      note: account.accountName,
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: TransactionsCopy.titleOf(record),
      kind: NotificationKind.transaction,
      transactionId: record.id,
    );
    _ledger.notifyChanged();
    return _entry(key, 'withdrawal|${account.id}|${amount.currency.code}|${amount.minor}', record, debits: [total]);
  }

  _JournalEntry _entry(
    String key,
    String requestHash,
    TransactionRecord record, {
    List<Money> debits = const [],
    List<Money> credits = const [],
  }) {
    final lags = MockSwitches.sendOutcome.value == MockSendOutcome.timeoutAfterCommit;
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
      throw const ZlApiException(StepUpCopy.pinIncorrect, code: ZlErrorCode.pinIncorrect);
    }
  }

  void _enforceOutcome() {
    switch (MockSwitches.sendOutcome.value) {
      case MockSendOutcome.fail:
        throw const ZlApiException(MockCopy.transferFailed);
      case MockSendOutcome.rateLimited:
        throw const ZlApiException(
          MockCopy.transferFailed,
          code: ZlErrorCode.rateLimited,
          details: {'retryAfter': _retryAfterSeconds},
        );
      case MockSendOutcome.limitExceeded:
        throw const ZlApiException(MockCopy.limitExceeded, code: ZlErrorCode.limitExceeded);
      case MockSendOutcome.approve:
      case MockSendOutcome.timeoutAfterCommit:
      case MockSendOutcome.stepUpRequired:
        return;
    }
  }

  void _requireChannelEnabled(PaymentChannel channel) {
    if (MockSwitches.disabledChannels.value.contains(channel)) {
      throw const ZlApiException(MockCopy.channelDisabled, code: ZlErrorCode.channelDisabled);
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
    return _store.write(_journalKey, jsonEncode([for (final entry in _journal.values) entry.toJson()]));
  }

  Wallet _priced(Wallet wallet) {
    return wallet.copyWith(usdValue: MockRates.usdOf(wallet.balance), accountDetails: _served(wallet.accountDetails));
  }

  AccountDetails? _served(AccountDetails? details) {
    final address = details?.walletAddress;
    if (details == null || address == null) return details;
    return details.copyWith(walletAddress: MockSwitches.depositAddressOf(address));
  }

  void _requireAccountAllowed(Currency currency, {required bool consent, String? type}) {
    if (currency.isStablecoin) return;
    if (currency == MockCurrencies.usd &&
        (MockSwitches.usdAccountComingSoon.value || !MockWalletPolicy.usdAccountTypes.contains(type))) {
      throw const ZlApiException(MockCopy.accountTypeRequired, code: ZlErrorCode.validation, statusCode: 400);
    }
    if (!_accounts.user.canMoveMoney) {
      throw ZlApiException(
        currency == MockCurrencies.ngn ? MockCopy.virtualAccountTierRequired : MockCopy.provisionTierRequired,
        code: ZlErrorCode.kycTierRequired,
        statusCode: 403,
      );
    }
    if (currency == MockCurrencies.ngn && !consent) {
      throw const ZlApiException(
        MockCopy.consentRequired,
        code: ZlErrorCode.validation,
        statusCode: 400,
        fieldErrors: [ZlFieldError(field: 'consent', message: MockCopy.consentRequired)],
      );
    }
  }

  AccountDetails _buildDetails(Currency currency, CryptoNetwork? requested) {
    final holder = _accounts.user.fullName;
    final reference = 'ZLN-${_accounts.user.username.toUpperCase()}';
    if (currency.isStablecoin) {
      final network = requested ?? MockCryptoNetworks.deposit.first;
      return AccountDetails(
        accountName: 'Zolan ${currency.code} Wallet',
        walletAddress: _addressOn(currency, network),
        network: network,
      );
    }
    // TODO(api): GAPS S15, GBP and EUR have no endpoint, the details below are invented
    switch (currency) {
      case MockCurrencies.gbp:
        return AccountDetails(
          accountName: holder,
          bankName: 'ClearBank Ltd',
          accountNumber: _digits(8),
          routingNumber: '04-00-75',
          swiftCode: 'CLRBGB22',
          reference: reference,
        );
      case MockCurrencies.eur:
        return AccountDetails(
          accountName: holder,
          bankName: 'Zolan EU Partner Bank',
          accountNumber: 'LT${_digits(2)}3250${_digits(12)}',
          swiftCode: 'LHVBLT22',
          reference: reference,
        );
      default:
        return AccountDetails(
          accountName: 'Zolan / $holder',
          bankName: 'Wema Bank',
          accountNumber: _digits(10),
          reference: reference,
        );
    }
  }

  String _addressOn(Currency currency, CryptoNetwork network) {
    final seeded = Random(Object.hash(currency.code, network.id, _accounts.user.username));
    return switch (network.id) {
      'solana' => _base58(seeded, 44),
      'sui' => '0x${_hex(seeded, 64)}',
      _ => '0x${_hex(seeded, 40)}',
    };
  }

  String _base58(Random source, int length) {
    const alphabet = '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';
    return List<String>.generate(length, (_) => alphabet[source.nextInt(alphabet.length)]).join();
  }

  String _depositSource(PaymentChannel channel) => MockWalletPolicy.depositSources[channel]!;

  String _digits(int length) {
    return List<int>.generate(length, (_) => _random.nextInt(10)).join();
  }

  String _hex(Random source, int length) {
    const alphabet = '0123456789abcdef';
    return List<String>.generate(length, (_) => alphabet[source.nextInt(16)]).join();
  }
}
