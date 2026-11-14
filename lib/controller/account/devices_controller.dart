import 'package:get/get.dart';
import 'package:zolan/core/copy/device_copy.dart';
import 'package:zolan/core/data/device_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/trusted_device.dart';
import 'package:zolan/model/common/load_state.dart';

class DevicesController extends GetxController {
  DevicesController(this._devices);

  final DeviceRepository _devices;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<TrustedDevice> items = <TrustedDevice>[].obs;
  final RxBool isConfirming = false.obs;
  final RxnString pinError = RxnString();
  final RxInt pinErrorCount = 0.obs;

  List<TrustedDevice> get others =>
      items.where((device) => !device.isCurrent).toList();

  Future<void> load() async {
    if (items.isEmpty) state.value = LoadState.loading;
    try {
      items.assignAll(await _devices.list());
      state.value = LoadState.loaded;
    } on ZlApiException catch (error) {
      state.value = items.isEmpty ? LoadState.failed : LoadState.loaded;
      ZlToast.error(error.message);
    }
  }

  void resetPin() {
    pinError.value = null;
    isConfirming.value = false;
  }

  Future<bool> revoke(TrustedDevice device, String pin) {
    return _confirm(() async {
      await _devices.revoke(device.id, pin);
      items.removeWhere((item) => item.id == device.id);
    }, DeviceCopy.revoked);
  }

  Future<bool> revokeOthers(String pin) {
    return _confirm(() async {
      await _devices.revokeOthers(pin);
      items.removeWhere((item) => !item.isCurrent);
    }, DeviceCopy.revokedOthers);
  }

  Future<bool> _confirm(
    Future<void> Function() action,
    String successMessage,
  ) async {
    pinError.value = null;
    isConfirming.value = true;
    try {
      await action();
      ZlToast.success(successMessage);
      return true;
    } on ZlApiException catch (error) {
      if (error.code == ZlErrorCode.pinIncorrect) {
        pinError.value = DeviceCopy.pinIncorrect;
        pinErrorCount.value++;
        return false;
      }
      ZlToast.error(error.message);
      return true;
    } finally {
      isConfirming.value = false;
    }
  }
}
