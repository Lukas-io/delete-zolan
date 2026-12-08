import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';

mixin ZlFormErrors on GetxController {
  static const String amountField = 'amount';

  final RxMap<String, String> fieldErrors = <String, String>{}.obs;

  bool get hasFieldErrors => fieldErrors.isNotEmpty;

  String? get amountError => fieldErrors[amountField];

  String? fieldErrorOf(String field) => fieldErrors[field];

  void clearFieldError(String field) {
    if (fieldErrors.containsKey(field)) fieldErrors.remove(field);
  }

  void resetFieldErrors() => fieldErrors.clear();

  bool applyFieldErrors(ZlApiException error) {
    if (error.fieldErrors.isEmpty) return false;
    fieldErrors.assignAll({for (final item in error.fieldErrors) item.field: item.message});
    return true;
  }

  void failAmount(ZlApiException error) => fieldErrors[amountField] = error.message;

  void clearAmountError() => clearFieldError(amountField);
}
