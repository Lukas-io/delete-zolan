import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/validation/zl_bvn.dart';
import 'package:zolan/core/validation/zl_validation.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet_group.dart';

class AccountRequestController extends GetxController {
  AccountRequestController(this.currency, this._wallets);

  final Currency currency;
  final WalletController _wallets;

  final RxString bvn = ''.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isCreated = false.obs;

  ZlValidation get bvnValidation => ZlBvn.validate(bvn.value);

  bool get isBvnValid => bvnValidation.isValid;

  bool get canSubmit => !isSubmitting.value && (!currency.needsBvn || isBvnValid);

  void setBvn(String value) => bvn.value = value;

  Future<bool> createAccount() async {
    if (isSubmitting.value || !canSubmit) return false;
    isSubmitting.value = true;
    try {
      await _wallets.createAccount(currency, bvn: currency.needsBvn ? bvn.value : null);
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
