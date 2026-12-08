import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/data/mock_payment_catalog.dart';
import 'package:zolan/core/data/payee_repository.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/copy/withdraw_copy.dart';
import 'package:zolan/model/wallet/bank_account.dart';
import 'package:zolan/model/wallet/bank_directory.dart';

abstract interface class BankAccountRepository {
  Future<List<BankAccount>> list();

  Future<BankDirectory> directory();

  Future<String> resolveName({required String accountNumber, required String bankName});

  Future<BankAccount> add({
    required String accountNumber,
    required String bankName,
    required String accountName,
    TransactionAuth? auth,
  });

  Future<void> delete(String id);
}

class MockBankAccountRepository implements BankAccountRepository {
  MockBankAccountRepository(this._verifyPin);

  final Future<bool> Function(String pin) _verifyPin;
  final List<BankAccount> _accounts = [];
  int _sequence = 100;

  @override
  Future<List<BankAccount>> list() async {
    // TODO(api): no saved bank account endpoint, nearest is GET /transfer/recipients (BACKEND-MAP issue 3, M3, draft 31)
    await MockLatency.wait(MockCall.list);
    return List.unmodifiable(_accounts);
  }

  @override
  Future<BankDirectory> directory() async {
    // TODO(api): GET /transfer/institutions?country_iso_code=NG, GET /kora/banks answers 500 (BACKEND-MAP E2)
    await MockLatency.wait(MockCall.list);
    return const BankDirectory(banks: MockPaymentCatalog.withdrawBanks, accountNumberRule: MockPaymentCatalog.nuban);
  }

  @override
  Future<String> resolveName({required String accountNumber, required String bankName}) async {
    // TODO(api): GAPS S23 account name lookup for a saved bank account, POST /kora/banks/resolve is the nearest
    await MockLatency.wait();
    return MockPayeeRepository.evaluate(
      channel: PaymentChannel.bank,
      payout: MockPaymentCatalog.ngn,
      identifier: accountNumber,
    ).name;
  }

  @override
  Future<BankAccount> add({
    required String accountNumber,
    required String bankName,
    required String accountName,
    TransactionAuth? auth,
  }) async {
    // TODO(api): GAPS S91, POST /kora/banks/resolve names the holder, saving and the PIN check have no endpoint (BACKEND-MAP issue 3, draft 31)
    await MockLatency.wait(MockCall.action);
    await _requireAuth(auth);
    final isKnown = _accounts.any((item) => item.accountNumber == accountNumber && item.bankName == bankName);
    if (isKnown) throw const ZlApiException(WithdrawCopy.accountExists);
    final account = BankAccount(
      id: 'bnk_${_sequence++}',
      bankName: bankName,
      accountNumber: accountNumber,
      accountName: accountName,
    );
    _accounts.add(account);
    return account;
  }

  Future<void> _requireAuth(TransactionAuth? auth) async {
    if (auth == null) {
      if (MockSwitches.sendOutcome.value != MockSendOutcome.stepUpRequired) return;
      throw const ZlApiException(
        StepUpCopy.stepUpAgain,
        code: ZlErrorCode.stepUpRequired,
        details: {
          'methods': ['pin'],
        },
      );
    }
    final pin = switch (auth) {
      PinAuth(:final pin) => pin,
    };
    final isCorrect = await _verifyPin(pin);
    if (!isCorrect) throw const ZlApiException(StepUpCopy.pinIncorrect, code: ZlErrorCode.pinIncorrect);
  }

  @override
  Future<void> delete(String id) async {
    // TODO(api): saved bank account delete has no endpoint (BACKEND-MAP issue 3, draft 31)
    await MockLatency.wait(MockCall.action);
    _accounts.removeWhere((item) => item.id == id);
  }
}
