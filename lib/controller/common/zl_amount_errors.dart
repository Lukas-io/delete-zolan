import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

mixin ZlAmountErrors on GetxController {
  final Rxn<ZlFieldFailure> amountError = Rxn<ZlFieldFailure>();

  void failAmount(ZlApiException error) => amountError.value = ZlFieldFailure.server(error.message);

  void clearAmountError() => amountError.value = null;
}
