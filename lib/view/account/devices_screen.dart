import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/account/devices_controller.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_presence.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_notice_banner.dart';
import 'package:zolan/design/widgets/zl_pin_sheet.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/account/trusted_device.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> with ZlNoticeListener<DevicesScreen> {
  final DevicesController _controller = Get.find<DevicesController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_controller.notice);
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  Future<void> _revoke(TrustedDevice device) async {
    final isConfirmed = await showZlConfirmSheet(
      context,
      title: context.strings.deviceRevokeSheetTitle,
      body: context.strings.deviceRevokeSheetBody,
      confirmLabel: context.strings.deviceRevokeConfirm,
      isDestructive: true,
    );
    if (!isConfirmed || !mounted) return;
    await _askPin((pin) => _controller.revoke(device, pin));
  }

  Future<void> _revokeOthers() async {
    final isConfirmed = await showZlConfirmSheet(
      context,
      title: context.strings.deviceRevokeOthersSheetTitle,
      body: context.strings.deviceRevokeOthersSheetBody,
      confirmLabel: context.strings.deviceRevokeConfirm,
      isDestructive: true,
    );
    if (!isConfirmed || !mounted) return;
    await _askPin(_controller.revokeOthers);
  }

  Future<void> _askPin(Future<bool> Function(String pin) submit) {
    return showZlPinSheet<bool>(
      context,
      title: context.strings.devicePinTitle,
      subtitle: context.strings.devicePinBody,
      onSubmit: (pin) async {
        final isDone = await submit(pin);
        if (isDone) return const ZlPinSheetResult.done(true);
        return ZlPinSheetResult.retry(ZlL10n.strings.devicePinIncorrect);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.deviceTitle),
      body: Obx(() {
        final phase = _controller.state.value;
        return ZlHandoff(value: phase, child: _body(phase));
      }),
    );
  }

  Widget _body(LoadState phase) {
    switch (phase) {
      case LoadState.idle:
      case LoadState.loading:
        return const ZlContentSpinner(size: 24);
      case LoadState.failed:
        return ZlStateCard(onAction: _controller.load);
      case LoadState.loaded:
        return ZlPullRefresh(onRefresh: _controller.load, child: _list());
    }
  }

  Widget _list() {
    final others = _controller.others;
    final current = _controller.items.where((device) => device.isCurrent).toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4),
      children: [
        for (var i = 0; i < current.length; i++) _currentRow(current[i]).zlEnter(context, index: i),
        if (others.isEmpty)
          ZlEmptyState(
            icon: ZlIcons.phone,
            title: context.strings.deviceEmptyTitle,
            body: context.strings.deviceEmptyBody,
          ).zlEnter(context, index: 1)
        else ...[
          for (var i = 0; i < others.length; i++)
            KeyedSubtree(
              key: ValueKey(others[i].id),
              child: ZlPresence(
                isVisible: !_controller.removing.contains(others[i].id),
                axis: Axis.vertical,
                child: _DeviceRow(device: others[i], onRevoke: () => _revoke(others[i])).zlEnter(context, index: i + 1),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s4, ZlSpace.gutter, 0),
            child: ZlButton(
              label: context.strings.deviceRevokeOthers,
              variant: ZlButtonVariant.destructive,
              onPressed: _revokeOthers,
            ),
          ).zlEnter(context, index: others.length + 1),
        ],
      ],
    );
  }

  Widget _currentRow(TrustedDevice device) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DeviceRow(device: device),
        if (device.notice != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter, vertical: ZlSpace.s2),
            child: ZlNoticeBanner(message: device.notice!, tone: ZlNoticeTone.warning),
          ),
      ],
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.device, this.onRevoke});

  final TrustedDevice device;
  final VoidCallback? onRevoke;

  String _platform(BuildContext context) => switch (device.platform) {
    DevicePlatform.ios => context.strings.devicePlatformIos,
    DevicePlatform.android => context.strings.devicePlatformAndroid,
  };

  String _lastSeen(BuildContext context) {
    final since = DateTime.now().difference(device.lastSeen);
    final strings = context.strings;
    if (since.inMinutes < 1) return strings.deviceLastSeen('now', 0);
    if (since.inHours < 1) return strings.deviceLastSeen('minutes', since.inMinutes);
    if (since.inDays < 1) return strings.deviceLastSeen('hours', since.inHours);
    return strings.deviceLastSeen('days', since.inDays);
  }

  Widget _trailing(BuildContext context) {
    if (device.isCurrent) {
      return ZlBadge(label: context.strings.deviceThisDevice, tone: ZlBadgeTone.brand);
    }
    return Semantics(
      button: true,
      label: '${context.strings.deviceRevoke} ${device.name}',
      excludeSemantics: true,
      child: ZlPressable.text(
        onTap: onRevoke,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Center(
            child: Text(
              context.strings.deviceRevoke,
              style: context.type.bodyMedium.copyWith(color: context.colors.danger),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      child: ZlListRow(
        title: device.name,
        subtitle: '${_platform(context)} · ${_lastSeen(context)}',
        leading: const ZlRowIcon(ZlIcons.phone),
        trailing: _trailing(context),
      ),
    );
  }
}
