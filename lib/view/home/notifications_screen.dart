import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/home/notifications_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_centered_scroll.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_segmented.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/app_notification.dart';
import 'package:zolan/design/widgets/zl_entry_row.dart';
import 'package:zolan/design/widgets/zl_transaction_row.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationsController _notifications = Get.find<NotificationsController>();

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.homeNotificationsTitle),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Obx(
              () => ZlSegmented(
                labels: [context.strings.homeForYou, context.strings.homeGeneral],
                index: _notifications.isGeneral.value ? 1 : 0,
                onChanged: (index) => _notifications.selectGeneral(index == 1),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final state = _notifications.state.value;
              final items = _notifications.visible;
              return ZlHandoff(
                value: (state, _notifications.isGeneral.value),
                child: switch (state) {
                  LoadState.loaded => _list(items),
                  LoadState.failed => ZlStateCard(onAction: _notifications.load, onRefresh: _notifications.load),
                  _ => const ZlContentSpinner(),
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _list(List<AppNotification> items) {
    return ZlPullRefresh(
      onRefresh: _notifications.load,
      child: items.isEmpty
          ? ZlCenteredScroll(
              child: ZlEmptyState(
                title: context.strings.homeNoNotifications,
                body: context.strings.homeNoNotificationsBody,
                icon: ZlIcons.bell,
                padding: EdgeInsets.zero,
              ),
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s6),
              itemCount: items.length,
              itemBuilder: (context, index) =>
                  _NotificationRow(notification: items[index], showsDivider: index < items.length - 1),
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
      return ZlTransactionRow.feed(
        transaction: transaction,
        showsDivider: showsDivider,
        onTap: () => context.push(HomeRoutes.transactionDetailOf(transaction.id)),
      );
    }
    final date = ZlFormat.ordinalDate(n.createdAt);
    return ZlEntryRow(
      avatar: ZlAvatar(icon: glyphOf(n.kind)),
      title: n.title,
      subtitle: date,
      semanticsLabel: '${n.title}, $date',
      showsDivider: showsDivider,
    );
  }
}
