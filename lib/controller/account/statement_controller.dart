import 'dart:io';

import 'package:get/get.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/controller/common/zl_notices.dart';

class StatementController extends GetxController with ZlNotices {
  StatementController(this._transactions);

  static const String _scopeName = 'statement';

  final TransactionRepository _transactions;

  final Rxn<DateTime> start = Rxn<DateTime>();
  final Rxn<DateTime> end = Rxn<DateTime>();
  final RxBool isDownloading = false.obs;

  bool get hasRange => start.value != null && end.value != null;

  bool get canDownload => hasRange && !isDownloading.value;

  @override
  void onInit() {
    super.onInit();
    ZlUserScope.register(_scopeName, reset);
  }

  @override
  void onClose() {
    ZlUserScope.unregister(_scopeName);
    super.onClose();
  }

  void reset() {
    start.value = null;
    end.value = null;
    isDownloading.value = false;
  }

  void setStart(DateTime value) {
    start.value = value;
    final currentEnd = end.value;
    if (currentEnd != null && currentEnd.isBefore(value)) end.value = null;
  }

  void setEnd(DateTime value) => end.value = value;

  Future<File?> export() async {
    if (!canDownload) return null;
    isDownloading.value = true;
    try {
      final path = await _transactions.exportStatement(from: start.value, to: end.value);
      return File(path);
    } on ZlApiException catch (error) {
      notifyFailure(error);
      return null;
    } finally {
      isDownloading.value = false;
    }
  }
}
