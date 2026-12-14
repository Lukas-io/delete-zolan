import 'package:zolan/core/data/wallet_repository.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:zolan/core/data/mock_account_details_builder.dart';
import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/mock_wallet_journal.dart';
import 'package:zolan/core/data/mock_messages.dart';
import 'package:zolan/core/data/mock_crypto_networks.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/mock_rates.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/mock_wallet_policy.dart';
import 'package:zolan/core/data/mock_payee_repository.dart';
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

class MockWalletRepository implements WalletRepository {
  MockWalletRepository(this._ledger, this._accounts, this._verifyPin, {ZlSecureStore? store})
    : _store = store ?? ZlSecureStore.instance,
      _details = MockAccountDetailsBuilder(_accounts);

  static const Duration _quoteLifetime = Duration(minutes: 30);
  static const Duration _previewLifetime = Duration(minutes: 5);
  static const Duration _commitLag = Duration(seconds: 5);
  static const Duration _processingLag = Duration(seconds: 20);
  static const int _retryAfterSeconds = 30;
  static const String _journalKey = 'zl_mock_money_journal';

  final MockLedger _ledger;
  final MockAccountStore _accounts;
  final Future<bool> Function(String pin) _verifyPin;
  final ZlSecureStore _store;
  final MockAccountDetailsBuilder _details;
  final Map<String, MockStoredPreview> _previews = {};
  final Map<String, ConversionQuote> _quotes = {};
  final Map<String, MockJournalEntry> _journal = {};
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
    final created = current.copyWith(accountDetails: _details.build(currency, network));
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
      address: MockSwitches.depositAddressOf(storedAddress ?? _details.addressOn(currency, chosen)),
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
    // TODO(api): GAPS S102, deposits arrive by webhook, the real call reads the new transaction and balance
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
      title: MockMessages.transactionNotification(record),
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
      throw const ZlApiException(MockMessages.amountInvalid);
    }
    if (recipient.name.trim().isEmpty) {
      throw const ZlApiException(MockMessages.chooseRecipient);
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
          const ServerNotice(kind: ServerNoticeKind.firstPayment, message: MockMessages.previewFirstPayment),
        if (MockSwitches.isNewDevice.value)
          const ServerNotice(kind: ServerNoticeKind.newDeviceCoolingOff, message: MockMessages.previewNewDevice),
      ],
    );
    _previews[preview.id] = MockStoredPreview(preview, recipient);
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
    // TODO(api): GAPS S11, there is no withdraw endpoint, nearest are POST /transfer/quote and POST /transfer (BACKEND-MAP issue 3, M3, draft 31)
    await MockLatency.wait(MockCall.action);
    return _once(
      idempotencyKey,
      requestHash: 'withdrawal|${account.id}|${amount.currency.code}|${amount.minor}',
      commit: () => _commitWithdrawal(amount: amount, account: account, auth: auth, key: idempotencyKey),
    );
  }

  ConversionQuote _quote({required Money amount, required Currency to}) {
    if (!amount.isPositive) {
      throw const ZlApiException(MockMessages.amountInvalid);
    }
    final from = amount.currency;
    if (from == to) {
      throw const ZlApiException(MockMessages.sameCurrency);
    }
    // TODO(api): GAPS M1, the server converts NGN and CNY only, every other pair answers 400 Unsupported currency pair
    final rate = MockRates.between(from, to);
    // TODO(api): GAPS S67, what totalAmount and netFromAmount mean with a non zero fee is unproven, every logged quote had a zero fee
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
    required Future<MockJournalEntry> Function() commit,
  }) async {
    await _loadJournal();
    final known = _journal[key];
    if (known != null) {
      if (known.requestHash != requestHash) {
        throw const ZlApiException(MockMessages.keyConflict, code: ZlErrorCode.idempotencyConflict);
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

  bool get _timesOutAfterCommit =>
      MockSwitches.sendOutcome.value == MockSendOutcome.timeoutAfterCommit ||
      MockSwitches.sendOutcome.value == MockSendOutcome.stillProcessing;

  Future<TransactionRecord> _record(Future<MockJournalEntry> Function() commit) async {
    final entry = await commit();
    _journal[entry.key] = entry;
    await _persistJournal();
    if (_timesOutAfterCommit) {
      throw const ZlApiException(MockMessages.timedOut, code: ZlErrorCode.timeout);
    }
    return entry.record;
  }

  Future<MockJournalEntry> _commitTransfer({
    required String previewId,
    required TransactionAuth auth,
    required String key,
    String? note,
  }) async {
    final stored = _previews[previewId];
    if (stored == null || stored.preview.isExpired) {
      throw const ZlApiException(MockMessages.previewMissing, code: ZlErrorCode.quoteExpired);
    }
    final preview = stored.preview;
    if (stored.consumedBy != null && stored.consumedBy != key) {
      throw const ZlApiException(MockMessages.keyConflict, code: ZlErrorCode.idempotencyConflict);
    }
    _requireChannelEnabled(preview.channel);
    await _authorise(auth);
    _enforceOutcome();
    final currency = preview.amount.currency;
    if (_ledger.wallet(currency).balance < preview.total) {
      throw const ZlApiException(MockMessages.insufficientBalance);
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
      note: trimmed.isNotEmpty ? trimmed : MockMessages.recipientNote(stored.recipient),
    );
    _ledger.addTransaction(record);
    _ledger.addNotification(
      title: MockMessages.transactionNotification(record),
      kind: NotificationKind.transaction,
      transactionId: record.id,
    );
    if (!settlesInstantly) _ledger.settleLater(record.id);
    _ledger.notifyChanged();
    return _entry(key, 'transfer|$previewId|$trimmed', record, debits: [preview.total]);
  }

  Future<MockJournalEntry> _commitConversion({
    required String quoteId,
    required TransactionAuth? auth,
    required String key,
  }) async {
    final quote = _quotes[quoteId];
    if (quote == null || quote.isExpired) {
      throw const ZlApiException(MockMessages.quoteMissing, code: ZlErrorCode.quoteExpired);
    }
    if (auth == null && MockSwitches.sendOutcome.value == MockSendOutcome.stepUpRequired) {
      throw const ZlApiException(
        MockMessages.stepUpStepUpAgain,
        code: ZlErrorCode.stepUpRequired,
        details: {
          'methods': ['pin'],
        },
      );
    }
    if (auth != null) await _authorise(auth);
    _enforceOutcome();
    if (_ledger.wallet(quote.from).balance < quote.totalAmount) {
      throw const ZlApiException(MockMessages.conversionInsufficient);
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
      title: MockMessages.transactionNotification(record),
      kind: NotificationKind.transaction,
      transactionId: record.id,
    );
    _ledger.notifyChanged();
    return _entry(key, 'conversion|$quoteId', record, debits: [quote.totalAmount], credits: [quote.toAmount]);
  }

  Future<MockJournalEntry> _commitWithdrawal({
    required Money amount,
    required BankAccount account,
    required TransactionAuth? auth,
    required String key,
  }) async {
    if (!amount.isPositive) {
      throw const ZlApiException(MockMessages.amountInvalid);
    }
    if (auth == null && MockSwitches.sendOutcome.value == MockSendOutcome.stepUpRequired) {
      throw const ZlApiException(
        MockMessages.stepUpStepUpAgain,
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
      throw const ZlApiException(MockMessages.insufficientBalance);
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
      title: MockMessages.transactionNotification(record),
      kind: NotificationKind.transaction,
      transactionId: record.id,
    );
    _ledger.notifyChanged();
    return _entry(key, 'withdrawal|${account.id}|${amount.currency.code}|${amount.minor}', record, debits: [total]);
  }

  MockJournalEntry _entry(
    String key,
    String requestHash,
    TransactionRecord record, {
    List<Money> debits = const [],
    List<Money> credits = const [],
  }) {
    final lag = switch (MockSwitches.sendOutcome.value) {
      MockSendOutcome.timeoutAfterCommit => _commitLag,
      MockSendOutcome.stillProcessing => _processingLag,
      _ => Duration.zero,
    };
    return MockJournalEntry(
      key: key,
      requestHash: requestHash,
      record: record,
      debits: debits,
      credits: credits,
      visibleAt: DateTime.now().add(lag),
    );
  }

  Future<void> _authorise(TransactionAuth auth) async {
    final pin = switch (auth) {
      PinAuth(:final pin) => pin,
    };
    final isCorrect = await _verifyPin(pin);
    if (!isCorrect) {
      throw const ZlApiException(MockMessages.stepUpPinIncorrect, code: ZlErrorCode.pinIncorrect);
    }
  }

  void _enforceOutcome() {
    switch (MockSwitches.sendOutcome.value) {
      case MockSendOutcome.fail:
        throw const ZlApiException(MockMessages.transferFailed);
      case MockSendOutcome.rateLimited:
        throw const ZlApiException(
          MockMessages.transferFailed,
          code: ZlErrorCode.rateLimited,
          details: {'retryAfter': _retryAfterSeconds},
        );
      case MockSendOutcome.limitExceeded:
        throw const ZlApiException(MockMessages.limitExceeded, code: ZlErrorCode.limitExceeded);
      case MockSendOutcome.approve:
      case MockSendOutcome.timeoutAfterCommit:
      case MockSendOutcome.stillProcessing:
      case MockSendOutcome.stepUpRequired:
        return;
    }
  }

  void _requireChannelEnabled(PaymentChannel channel) {
    if (MockSwitches.disabledChannels.value.contains(channel)) {
      throw const ZlApiException(MockMessages.channelDisabled, code: ZlErrorCode.channelDisabled);
    }
  }

  Future<TransactionRecord> _applied(MockJournalEntry entry) async {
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
        final entry = MockJournalEntry.fromJson(item as Map<String, dynamic>);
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
      throw const ZlApiException(MockMessages.accountTypeRequired, code: ZlErrorCode.validation, statusCode: 400);
    }
    if (!_accounts.user.canMoveMoney) {
      throw ZlApiException(
        currency == MockCurrencies.ngn ? MockMessages.virtualAccountTierRequired : MockMessages.provisionTierRequired,
        code: ZlErrorCode.kycTierRequired,
        statusCode: 403,
      );
    }
    if (currency == MockCurrencies.ngn && !consent) {
      throw const ZlApiException(
        MockMessages.consentRequired,
        code: ZlErrorCode.validation,
        statusCode: 400,
        fieldErrors: [ZlFieldError(field: 'consent', message: MockMessages.consentRequired)],
      );
    }
  }

  String _depositSource(PaymentChannel channel) => MockWalletPolicy.depositSources[channel]!;
}
