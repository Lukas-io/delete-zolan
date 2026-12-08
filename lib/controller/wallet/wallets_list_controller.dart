import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/account_terms.dart';
import 'package:zolan/model/wallet/wallet_group.dart';

class WalletsListController extends GetxController with ZlLoads {
  WalletsListController(this._wallets, this._repository);

  final WalletController _wallets;
  final WalletRepository _repository;

  final Rx<WalletGroup> group = WalletGroup.cash.obs;
  final Rx<LoadState> termsState = LoadState.idle.obs;
  final RxMap<Currency, AccountTerms> terms = <Currency, AccountTerms>{}.obs;

  @override
  void onReady() {
    super.onReady();
    _wallets.load(isQuiet: _wallets.wallets.isNotEmpty);
    loadTerms();
  }

  Future<void> loadTerms() {
    return trackLoad(
      termsState,
      _repository.getAccountTerms,
      apply: (catalog) => terms.assignAll(catalog),
      showsLoading: terms.isEmpty,
      keepsStateOnFailure: terms.isNotEmpty,
    );
  }

  Future<void> reload() async {
    await Future.wait([_wallets.load(isQuiet: true), loadTerms()]);
  }

  void selectGroup(WalletGroup next) => group.value = next;

  bool isAvailable(Currency currency) => terms[currency]?.isAvailable ?? true;
}
