import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_amount_errors.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/bank_account_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/services/zl_stale_guard.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/core/services/zl_money_settlement.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/money_flow_outcome.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/bank_account.dart';
import 'package:zolan/model/wallet/withdraw_terms.dart';

enum WithdrawStep { methods, accounts }

class WithdrawController extends GetxController with ZlNotices, ZlLoads, ZlAmountErrors {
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
  final ZlStaleGuard _checks = ZlStaleGuard();

  static const Duration _checkDelay = Duration(milliseconds: 300);
  final RxString amountText = ''.obs;
  final RxBool isWithdrawing = false.obs;
  final RxBool isProcessing = false.obs;
  final Rxn<TransactionRecord> result = Rxn<TransactionRecord>();

  Money get money => Money.tryParse(amountText.value, currency) ?? Money.zero(currency);

  Money get balance => _wallets.walletOf(currency).balance;

  bool get isInsufficient => terms.value?.isSufficient == false;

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

  Future<void> _loadTerms({Money? amount}) async {
    final ticket = _checks.begin();
    try {
      final fetched = await _repository.getWithdrawTerms(currency, amount: amount);
      if (!_checks.isStale(ticket)) terms.value = fetched;
    } on Object {
      if (!_checks.isStale(ticket) && amount == null) terms.value = null;
    }
  }

  void showMethods() => step.value = WithdrawStep.methods;

  void showAccounts() => step.value = WithdrawStep.accounts;

  void select(BankAccount account) => selected.value = account;

  void setAmountText(String value) {
    amountText.value = value;
    clearAmountError();
    _checks.debounce(_checkDelay, () => _loadTerms(amount: money));
  }

  @override
  void onClose() {
    _checks.cancel();
    super.onClose();
  }

  Future<MoneyFlowOutcome> withdraw({TransactionAuth? auth}) async {
    final account = selected.value;
    if (!canWithdraw || account == null) return MoneyFlowOutcome.failed;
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

  Future<MoneyFlowOutcome> _settle(ZlMoneyOutcome outcome) {
    return ZlMoneySettlement.settle(
      outcome,
      onApproved: (record) async {
        result.value = record;
        await _wallets.load(isQuiet: true);
      },
      onPending: () => isProcessing.value = true,
      onStepUpUnavailable: () => notify(ZlNoticeKind.stepUpMethodUnavailable),
      onFailure: (error) {
        if (!error.code.endsSession) failAmount(error);
      },
    );
  }
}
