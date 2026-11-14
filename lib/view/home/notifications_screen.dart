import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/home/notifications_controller.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/app_notification.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationsController _notifications = Get.find<NotificationsController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _notifications.load());
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: HomeCopy.notificationsTitle),
      body: Obx(() {
        final state = _notifications.state.value;
        final items = _notifications.items.toList();
        return ZlHandoff(
          value: state,
          child: switch (state) {
            LoadState.loaded => _list(items),
            LoadState.failed => ZlStateCard(onAction: _notifications.load),
            _ => const ZlContentSpinner(),
          },
        );
      }),
    );
  }

  Widget _list(List<AppNotification> items) {
    return ZlPullRefresh(
      onRefresh: _notifications.load,
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.5,
                  child: const ZlEmptyState(
                    title: HomeCopy.noNotifications,
                    body: HomeCopy.noNotificationsBody,
                    icon: ZlIcons.bell,
                  ),
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, ZlSpace.s6),
              itemCount: items.length,
              itemBuilder: (context, index) => _NotificationRow(
                notification: items[index],
                showsDivider: index < items.length - 1,
              ).zlEnter(context, index: index),
            ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.notification, required this.showsDivider});

  final AppNotification notification;
  final bool showsDivider;

  static ZlIcons iconOf(NotificationKind kind) => switch (kind) {
    NotificationKind.transaction => ZlIcons.arrowUpRight,
    NotificationKind.security => ZlIcons.shield,
    NotificationKind.rate => ZlIcons.rates,
    NotificationKind.promotion => ZlIcons.info,
    NotificationKind.system => ZlIcons.bell,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = notification;
    return Semantics(
      container: true,
      label: '${n.title}, ${n.body}, ${ZlFormat.relativeTime(n.createdAt)}',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ZlSize.row),
        child: Row(
          children: [
            ZlAvatar(icon: iconOf(n.kind)),
            const SizedBox(width: ZlSpace.s3),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(n.title, style: context.type.bodyMedium),
                            const SizedBox(height: ZlSpace.s1),
                            Text(
                              n.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.body.copyWith(color: c.inkMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: ZlSpace.s3),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(ZlFormat.relativeTime(n.createdAt), style: context.type.small.copyWith(color: c.inkSubtle)),
                          if (!n.read) ...[
                            const SizedBox(height: ZlSpace.s1h),
                            Container(
                              width: ZlSpace.s2,
                              height: ZlSpace.s2,
                              decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
