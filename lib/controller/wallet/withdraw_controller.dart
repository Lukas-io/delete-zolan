import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/bank_account_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/bank_account.dart';
import 'package:zolan/model/wallet/withdraw_terms.dart';

enum WithdrawStep { methods, accounts }

enum WithdrawOutcome { done, processing, wrongPin, needsStepUp, failed }

class WithdrawController extends GetxController with ZlNotices, ZlLoads {
  WithdrawController(this._accounts, this._repository, this._wallets, this._intent, this.currency, {String? accountId})
    : _initialAccountId = accountId;

  final BankAccountRepository _accounts;
  final WalletRepository _repository;
  final WalletController _wallets;
  final ZlMoneyIntent _intent;
  final Currency currency;
  final String? _initialAccountId;

  final Rx<WithdrawStep> step = WithdrawStep.methods.obs;
  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<BankAccount> accounts = <BankAccount>[].obs;
  final Rxn<BankAccount> selected = Rxn<BankAccount>();
  final Rxn<WithdrawTerms> terms = Rxn<WithdrawTerms>();
  final RxString amountText = ''.obs;
  final RxBool isWithdrawing = false.obs;
  final RxBool isProcessing = false.obs;
  final Rxn<TransactionRecord> result = Rxn<TransactionRecord>();

  Money get money => Money.tryParse(amountText.value, currency) ?? Money.zero(currency);

  Money get balance => _wallets.walletOf(currency).balance;

  bool get isInsufficient => money > balance;

  bool get canWithdraw => money.isPositive && !isInsufficient && selected.value != null && !isWithdrawing.value;

  @override
  void onReady() {
    super.onReady();
    loadAccounts();
    _loadTerms();
    if (_wallets.wallets.isEmpty) _wallets.load(isQuiet: true);
  }

  Future<void> loadAccounts({bool isQuiet = false}) {
    return trackLoad(
      state,
      _accounts.list,
      apply: (fetched) {
        accounts.assignAll(fetched);
        final wanted = selected.value?.id ?? _initialAccountId;
        selected.value = fetched.where((item) => item.id == wanted).firstOrNull;
      },
      showsLoading: !isQuiet && accounts.isEmpty,
      keepsStateOnFailure: accounts.isNotEmpty,
    );
  }

  Future<void> _loadTerms() async {
    try {
      terms.value = await _repository.getWithdrawTerms(currency);
    } on Object {
      terms.value = null;
    }
  }

  void showMethods() => step.value = WithdrawStep.methods;

  void showAccounts() => step.value = WithdrawStep.accounts;

  void select(BankAccount account) => selected.value = account;

  void setAmountText(String value) => amountText.value = value;

  Future<WithdrawOutcome> withdraw({TransactionAuth? auth}) async {
    final account = selected.value;
    if (!canWithdraw || account == null) return WithdrawOutcome.failed;
    isWithdrawing.value = true;
    try {
      final amount = money;
      final outcome = await _intent.run(
        kind: ZlMoneyKind.withdrawal,
        fingerprint: ['withdrawal', account.id, amount.currency.code, amount.minor].join('|'),
        send: (key) => _repository.withdraw(amount: amount, account: account, idempotencyKey: key, auth: auth),
      );
      return await _settle(outcome);
    } finally {
      isWithdrawing.value = false;
    }
  }

  Future<WithdrawOutcome> _settle(ZlMoneyOutcome outcome) async {
    switch (outcome) {
      case ZlMoneyApproved(:final record):
        result.value = record;
        await _wallets.load(isQuiet: true);
        return WithdrawOutcome.done;
      case ZlMoneyPending():
        isProcessing.value = true;
        return WithdrawOutcome.processing;
      case ZlMoneyRejected(:final error):
        return _reject(error);
    }
  }

  WithdrawOutcome _reject(ZlApiException error) {
    switch (error.code) {
      case ZlErrorCode.pinIncorrect:
        return WithdrawOutcome.wrongPin;
      case ZlErrorCode.stepUpRequired:
        final methods = error.details['methods'];
        if (methods is List && !ZlStepUp.canSatisfy(methods)) {
          notify(ZlNoticeKind.stepUpMethodUnavailable);
          return WithdrawOutcome.failed;
        }
        return WithdrawOutcome.needsStepUp;
      default:
        if (!error.code.endsSession) notifyFailure(error);
        return WithdrawOutcome.failed;
    }
  }
}
