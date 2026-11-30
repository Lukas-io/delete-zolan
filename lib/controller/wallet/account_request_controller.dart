import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/validation/zl_bvn.dart';
import 'package:zolan/core/validation/zl_validation.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/wallet/wallet_group.dart';

class AccountRequestController extends GetxController with ZlNotices {
  AccountRequestController(this.currency, this._wallets);

  final Currency currency;
  final WalletController _wallets;

  // TODO(api): GAPS F9, the server takes consent and tier 1 for the virtual account, not a BVN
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
      await _wallets.createAccount(currency, consent: currency.needsBvn);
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
