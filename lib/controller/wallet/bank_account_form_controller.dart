import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/data/bank_account_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/validation/zl_nuban.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/wallet/bank_account.dart';

class BankAccountFormController extends GetxController with ZlNotices, ZlLoads {
  BankAccountFormController(this._repository, this._session);

  final BankAccountRepository _repository;
  final SessionController _session;
  final ZlStaleGuard _lookups = ZlStaleGuard();

  static const Duration _typingPause = Duration(milliseconds: 350);

  final Rx<LoadState> banksState = LoadState.idle.obs;
  final RxList<String> banks = <String>[].obs;
  final RxnString bank = RxnString();
  final RxString accountNumber = ''.obs;
  final RxString accountName = ''.obs;
  final RxBool isResolvingName = false.obs;
  final RxnString lookupError = RxnString();
  final RxBool isSaving = false.obs;

  String get fullName => _session.user.value?.fullName ?? '';

  bool get canSave =>
      ZlNuban.validate(accountNumber.value.trim()).isValid &&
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
    return trackLoad(banksState, _repository.banks, apply: banks.assignAll, keepsStateOnFailure: banks.isNotEmpty);
  }

  void chooseBank(String value) {
    bank.value = value;
    _scheduleLookup();
  }

  void setAccountNumber(String value) {
    accountNumber.value = value;
    _scheduleLookup();
  }

  void _scheduleLookup() {
    _lookups.cancel();
    accountName.value = '';
    lookupError.value = null;
    final isReady = bank.value != null && ZlNuban.validate(accountNumber.value.trim()).isValid;
    isResolvingName.value = isReady;
    if (isReady) _lookups.debounce(_typingPause, _lookupName);
  }

  Future<void> _lookupName() async {
    final ticket = _lookups.begin();
    try {
      final name = await _repository.resolveName(accountNumber: accountNumber.value.trim(), bankName: bank.value!);
      if (_lookups.isStale(ticket)) return;
      accountName.value = name;
    } on ZlApiException catch (error) {
      if (_lookups.isStale(ticket)) return;
      lookupError.value = error.message;
    } on Object {
      if (_lookups.isStale(ticket)) return;
      lookupError.value = Copy.somethingWentWrong;
    }
    isResolvingName.value = false;
  }

  @override
  void onClose() {
    _lookups.cancel();
    super.onClose();
  }

  Future<BankAccount?> save() async {
    final chosen = bank.value;
    if (!canSave || chosen == null) return null;
    isSaving.value = true;
    try {
      return await _repository.add(
        accountNumber: accountNumber.value.trim(),
        bankName: chosen,
        accountName: accountName.value.trim(),
      );
    } on ZlApiException catch (error) {
      if (!error.code.endsSession) notifyFailure(error);
      return null;
    } on Object {
      notify(ZlNoticeKind.somethingWentWrong);
      return null;
    } finally {
      isSaving.value = false;
    }
  }
}
