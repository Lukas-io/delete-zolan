import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/data/referral_repository.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/referral/referral.dart';

class ReferralController extends GetxController with ZlLoads {
  ReferralController(this._repository);

  final ReferralRepository _repository;

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<ReferralSummary> summary = Rxn<ReferralSummary>();

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() => trackLoad(
    state,
    _repository.summary,
    apply: (value) => summary.value = value,
    keepsStateOnFailure: summary.value != null,
  );
}
