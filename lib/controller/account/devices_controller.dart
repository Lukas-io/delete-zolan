import 'package:get/get.dart';
import 'package:zolan/core/data/device_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/controller/common/zl_removals.dart';
import 'package:zolan/model/account/trusted_device.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_notice.dart';

class DevicesController extends GetxController with ZlNotices, ZlRemovals {
  DevicesController(this._devices);

  final DeviceRepository _devices;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<TrustedDevice> items = <TrustedDevice>[].obs;

  List<TrustedDevice> get others => items.where((device) => !device.isCurrent).toList();

  Future<void> load() async {
    if (items.isEmpty) state.value = LoadState.loading;
    try {
      items.assignAll(await _devices.list());
      state.value = LoadState.loaded;
    } on ZlApiException catch (error) {
      state.value = items.isEmpty ? LoadState.failed : LoadState.loaded;
      notifyFailure(error);
    }
  }

  Future<bool> revoke(TrustedDevice device, String pin) {
    return _confirm(() async {
      await removeCollapsing(
        device.id,
        delete: () => _devices.revoke(device.id, pin),
        drop: () => items.removeWhere((item) => item.id == device.id),
      );
    }, ZlNoticeKind.deviceRevoked);
  }

  Future<bool> revokeOthers(String pin) {
    return _confirm(() async {
      await _devices.revokeOthers(pin);
      items.removeWhere((item) => !item.isCurrent);
    }, ZlNoticeKind.otherDevicesRevoked);
  }

  Future<bool> _confirm(Future<void> Function() action, ZlNoticeKind success) async {
    try {
      await action();
      notify(success);
      return true;
    } on ZlApiException catch (error) {
      if (error.code == ZlErrorCode.pinIncorrect) {
        return false;
      }
      notifyFailure(error);
      return true;
    }
  }
}
