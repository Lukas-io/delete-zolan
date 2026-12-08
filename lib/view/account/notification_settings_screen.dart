import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/account/notification_settings_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_switch.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final NotificationSettingsController _controller = Get.find<NotificationSettingsController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountNotificationsTitle),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          children: [
            for (var i = 0; i < _controller.channels.length; i++)
              KeyedSubtree(
                key: ValueKey(_controller.channels[i].id),
                child: ZlListRow(
                  title: _controller.channels[i].title,
                  subtitle: _controller.channels[i].detail,
                  showsChevron: false,
                  trailing: ZlSwitch(
                    label: _controller.channels[i].title,
                    isOn: _controller.channels[i].isOn,
                    onChanged: (value) => _controller.set(_controller.channels[i], value),
                  ),
                ).zlEnter(context, index: i),
              ),
          ],
        ),
      ),
    );
  }
}
