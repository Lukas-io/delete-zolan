import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/model/common/money_flow_outcome.dart';
import 'package:zolan/model/common/zl_field_failure.dart';
import 'package:zolan/core/data/bank_account_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_account_name_lookup.dart';
import 'package:zolan/core/validation/zl_input_rule.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/bank_directory.dart';

class BankAccountFormController extends GetxController with ZlLoads {
  BankAccountFormController(this._repository, this._session);

  final BankAccountRepository _repository;
  final SessionController _session;
  final ZlAccountNameLookup _lookup = ZlAccountNameLookup();

  final Rx<LoadState> banksState = LoadState.idle.obs;
  final RxList<String> banks = <String>[].obs;
  final RxnString bank = RxnString();
  final RxString accountNumber = ''.obs;
  final RxString accountName = ''.obs;
  final Rxn<ZlInputRule> accountRule = Rxn<ZlInputRule>();
  final RxBool isSaving = false.obs;
  final Rxn<ZlFieldFailure> accountError = Rxn<ZlFieldFailure>();

  RxBool get isResolvingName => _lookup.isResolving;

  RxnString get lookupError => _lookup.error;

  bool get isAccountNumberValid => accountRule.value?.validate(accountNumber.value.trim()).isValid ?? false;

  String get fullName => _session.user.value?.fullName ?? '';

  bool get canSave =>
      isAccountNumberValid &&
      bank.value != null &&
      accountName.value.trim().isNotEmpty &&
      !isResolvingName.value &&
      !isSaving.value;

  @override
  void onReady() {
    super.onReady();
    loadBanks();
  }

  Future<void> loadBanks() {
    return trackLoad(banksState, _repository.directory, apply: _applyDirectory, keepsStateOnFailure: banks.isNotEmpty);
  }

  void _applyDirectory(BankDirectory directory) {
    banks.assignAll(directory.banks);
    accountRule.value = directory.accountNumberRule;
  }

  void chooseBank(String value) {
    bank.value = value;
    accountError.value = null;
    _scheduleLookup();
  }

  void setAccountNumber(String value) {
    accountNumber.value = value;
    accountError.value = null;
    _scheduleLookup();
  }

  void _scheduleLookup() {
    accountName.value = '';
    _lookup.schedule(
      isReady: bank.value != null && isAccountNumberValid,
      resolve: () => _repository.resolveName(accountNumber: accountNumber.value.trim(), bankName: bank.value!),
      onResolved: (name) => accountName.value = name,
    );
  }

  @override
  void onClose() {
    _lookup.dispose();
    super.onClose();
  }

  Future<MoneyFlowOutcome> save({TransactionAuth? auth}) async {
    final chosen = bank.value;
    if (!canSave || chosen == null) return MoneyFlowOutcome.failed;
    isSaving.value = true;
    accountError.value = null;
    try {
      await _repository.add(
        accountNumber: accountNumber.value.trim(),
        bankName: chosen,
        accountName: accountName.value.trim(),
        auth: auth,
      );
      return MoneyFlowOutcome.done;
    } on ZlApiException catch (error) {
      return _reject(error);
    } on Object {
      accountError.value = const ZlFieldFailure(ZlFieldIssue.somethingWentWrong);
      return MoneyFlowOutcome.failed;
    } finally {
      isSaving.value = false;
    }
  }

  MoneyFlowOutcome _reject(ZlApiException error) {
    switch (error.code) {
      case ZlErrorCode.pinIncorrect:
        return MoneyFlowOutcome.wrongPin;
      case ZlErrorCode.stepUpRequired:
        return MoneyFlowOutcome.needsStepUp;
      default:
        if (!error.code.endsSession) accountError.value = ZlFieldFailure.server(error.message);
        return MoneyFlowOutcome.failed;
    }
  }
}
