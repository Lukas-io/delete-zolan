import 'package:get/get.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

class StatementController extends GetxController {
  StatementController(this._transactions);

  final TransactionRepository _transactions;

  final Rxn<DateTime> start = Rxn<DateTime>();
  final Rxn<DateTime> end = Rxn<DateTime>();
  final RxBool isDownloading = false.obs;

  bool get hasRange => start.value != null && end.value != null;

  bool get canDownload => hasRange && !isDownloading.value;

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

  Future<void> download() async {
    if (!canDownload) return;
    isDownloading.value = true;
    try {
      await _transactions.exportStatement(from: start.value, to: end.value);
      ZlToast.success(AccountCopy.statementDownloaded);
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
    } finally {
      isDownloading.value = false;
    }
  }
}
