import 'package:get/get.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/load_state.dart';

class BeneficiariesController extends GetxController {
  BeneficiariesController(this._users);

  final UserRepository _users;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<Beneficiary> items = <Beneficiary>[].obs;
  final RxnString removingId = RxnString();

  Future<void> load() async {
    if (items.isEmpty) state.value = LoadState.loading;
    try {
      items.assignAll(await _users.getBeneficiaries());
      state.value = LoadState.loaded;
    } on ZlApiException catch (error) {
      state.value = items.isEmpty ? LoadState.failed : LoadState.loaded;
      ZlToast.error(error.message);
    }
  }

  Future<void> remove(Beneficiary beneficiary) async {
    removingId.value = beneficiary.id;
    try {
      await _users.deleteBeneficiary(beneficiary.id);
      items.removeWhere((item) => item.id == beneficiary.id);
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
    } finally {
      removingId.value = null;
    }
  }
}
