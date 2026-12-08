import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/wallet/account_terms.dart';

class AccountRequestController extends GetxController with ZlNotices, ZlLoads {
  AccountRequestController(this.currency, this._wallets, this._repository);

  final Currency currency;
  final WalletController _wallets;
  final WalletRepository _repository;

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<AccountTerms> terms = Rxn<AccountTerms>();
  final RxnString type = RxnString();
  final RxBool isSubmitting = false.obs;
  final RxBool isCreated = false.obs;

  bool get canSubmit {
    final current = terms.value;
    if (current == null || isSubmitting.value || !current.isAvailable) return false;
    return !current.hasTypes || type.value != null;
  }

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() {
    return trackLoad(
      state,
      _repository.getAccountTerms,
      apply: (catalog) => terms.value = catalog[currency],
    );
  }

  void selectType(String value) => type.value = value;

  Future<bool> createAccount() async {
    if (!canSubmit) return false;
    isSubmitting.value = true;
    try {
      // TODO(api): GAPS F9, the server takes consent and tier 1 for the virtual account
      await _wallets.createAccount(currency, consent: true, type: type.value);
      isCreated.value = true;
      return true;
    } catch (_) {
      notify(ZlNoticeKind.somethingWentWrong);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
