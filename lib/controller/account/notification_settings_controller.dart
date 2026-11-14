import 'package:get/get.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/notification_prefs.dart';
import 'package:zolan/model/account/notification_toggle.dart';

class NotificationSettingsController extends GetxController {
  NotificationSettingsController(this._users);

  final UserRepository _users;

  final Rxn<NotificationPrefs> prefs = Rxn<NotificationPrefs>();

  bool isOn(NotificationToggle toggle) {
    final current = prefs.value;
    return current != null && toggle.isOn(current);
  }

  Future<void> load() async {
    try {
      prefs.value = await _users.getNotificationPrefs();
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
    }
  }

  Future<void> set(NotificationToggle toggle, bool value) async {
    final previous = prefs.value;
    if (previous == null) return;
    prefs.value = toggle.apply(previous, value);
    try {
      await _users.updateNotificationPrefs(prefs.value!);
    } on ZlApiException catch (error) {
      prefs.value = previous;
      ZlToast.error(error.message);
    }
  }
}
