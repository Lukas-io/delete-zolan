import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/notification_channel.dart';

class NotificationSettingsController extends GetxController with ZlNotices {
  NotificationSettingsController(this._users);

  final UserRepository _users;

  final RxList<NotificationChannel> channels = <NotificationChannel>[].obs;

  Future<void> load() async {
    try {
      channels.assignAll(await _users.getNotificationChannels());
    } on ZlApiException catch (error) {
      notifyFailure(error);
    }
  }

  Future<void> set(NotificationChannel channel, bool value) async {
    final index = channels.indexWhere((item) => item.id == channel.id);
    if (index < 0) return;
    final previous = channels[index];
    channels[index] = previous.copyWith(isOn: value);
    try {
      channels.assignAll(await _users.setNotificationChannel(channel.id, isOn: value));
    } on ZlApiException catch (error) {
      channels[index] = previous;
      notifyFailure(error);
    }
  }
}
