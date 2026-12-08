import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/deposit_info.dart';

class WalletAddressController extends GetxController with ZlLoads {
  WalletAddressController(this._repository, this.currency);

  final WalletRepository _repository;
  final Currency currency;

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<DepositInfo> info = Rxn<DepositInfo>();
  final RxBool isSwitching = false.obs;

  final ZlStaleGuard _loads = ZlStaleGuard();

  @override
  void onReady() {
    super.onReady();
    _load();
  }

  @override
  void onClose() {
    _loads.cancel();
    super.onClose();
  }

  Future<void> selectNetwork(CryptoNetwork next) async {
    if (next == info.value?.network) return;
    isSwitching.value = true;
    await _load(network: next);
    isSwitching.value = false;
  }

  Future<void> retry() => _load(network: info.value?.network);

  Future<void> _load({CryptoNetwork? network}) {
    final ticket = _loads.begin();
    final hasData = info.value != null;
    return trackLoad(
      state,
      () => _repository.getDepositInfo(currency, network: network),
      apply: (value) => info.value = value,
      showsLoading: !hasData,
      keepsStateOnFailure: hasData,
      isStale: () => _loads.isStale(ticket),
    );
  }
}
