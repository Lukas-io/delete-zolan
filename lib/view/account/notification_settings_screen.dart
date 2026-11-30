import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/account/notification_settings_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_switch.dart';
import 'package:zolan/model/account/notification_toggle.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen>
    with ZlNoticeListener<NotificationSettingsScreen> {
  static const double _rowHeight = 52;

  final NotificationSettingsController _controller = Get.find<NotificationSettingsController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_controller.notice);
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.notificationsTitle),
      body: Obx(() {
        final isReady = _controller.prefs.value != null;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            for (final toggle in NotificationToggle.values)
              AccountSimpleRow(
                title: toggle.label,
                height: _rowHeight,
                trailing: ZlSwitch(
                  label: toggle.label,
                  isOn: _controller.isOn(toggle),
                  onChanged: isReady ? (value) => _controller.set(toggle, value) : null,
                ),
                onTap: isReady ? () => _controller.set(toggle, !_controller.isOn(toggle)) : null,
              ).zlEnter(context, index: toggle.index),
          ],
        );
      }),
    );
  }
}
