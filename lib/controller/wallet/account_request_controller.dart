import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet_group.dart';

class AccountRequestController extends GetxController {
  AccountRequestController(this.currency, this._wallets);

  static const int minBvnLength = 10;
  static const int maxBvnLength = 11;

  final Currency currency;
  final WalletController _wallets;

  final RxString bvn = ''.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isCreated = false.obs;

  bool get isBvnValid => bvn.value.length >= minBvnLength && bvn.value.length <= maxBvnLength;

  bool get canSubmit => !isSubmitting.value && (!currency.needsBvn || isBvnValid);

  void setBvn(String value) => bvn.value = value;

  Future<bool> createAccount() async {
    if (isSubmitting.value) return false;
    isSubmitting.value = true;
    try {
      await _wallets.createAccount(currency);
      isCreated.value = true;
      return true;
    } catch (_) {
      ZlToast.error(Copy.somethingWentWrong);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
