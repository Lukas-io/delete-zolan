import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_temp_files.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

class StatementController extends GetxController {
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

  Future<void> download() async {
    if (!canDownload) return;
    isDownloading.value = true;
    try {
      final path = await _transactions.exportStatement(from: start.value, to: end.value);
      await _share(File(path));
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
    } finally {
      isDownloading.value = false;
    }
  }

  Future<void> _share(File file) async {
    try {
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], sharePositionOrigin: _shareOrigin()));
    } finally {
      await ZlTempFiles.discard(file);
    }
  }

  Rect? _shareOrigin() {
    final context = Get.context;
    if (context == null) return null;
    final size = MediaQuery.sizeOf(context);
    return Rect.fromLTWH(size.width / 2, size.height, 1, 1);
  }
}
