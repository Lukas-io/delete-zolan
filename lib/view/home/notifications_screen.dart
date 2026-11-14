import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/home/notifications_controller.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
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
import 'package:zolan/view/home/widgets/home_entry_row.dart';
import 'package:zolan/view/home/widgets/home_format.dart';
import 'package:zolan/view/home/widgets/home_tx_row.dart';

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
          ? LayoutBuilder(
              builder: (context, constraints) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: constraints.maxHeight,
                    child: const ZlEmptyState(
                      title: HomeCopy.noNotifications,
                      body: HomeCopy.noNotificationsBody,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, ZlSpace.s6),
              itemCount: items.length,
              itemBuilder: (context, index) => _NotificationRow(
                notification: items[index],
                showsDivider: index < items.length - 1,
              ),
            ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.notification, required this.showsDivider});

  final AppNotification notification;
  final bool showsDivider;

  static ZlIcons glyphOf(NotificationKind kind) => switch (kind) {
    NotificationKind.transaction => ZlIcons.bell,
    NotificationKind.accountReady => ZlIcons.wallet,
    NotificationKind.verified => ZlIcons.shield,
    NotificationKind.signIn => ZlIcons.lock,
    NotificationKind.rate => ZlIcons.rates,
  };

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final transaction = n.transaction;
    if (transaction != null) {
      return HomeTxRow(
        transaction: transaction,
        showsDivider: showsDivider,
        onTap: () => context.push(HomeRoutes.transactionDetailOf(transaction.id)),
      );
    }
    final date = HomeFormat.date(n.createdAt);
    return HomeEntryRow(
      avatar: ZlAvatar(icon: glyphOf(n.kind)),
      title: n.title,
      subtitle: date,
      semanticsLabel: '${n.title}, $date',
      showsDivider: showsDivider,
    );
  }
}
