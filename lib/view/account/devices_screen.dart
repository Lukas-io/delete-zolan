import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/account/devices_controller.dart';
import 'package:zolan/core/copy/device_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_notice.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/account/trusted_device.dart';
import 'package:zolan/model/common/load_state.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final DevicesController _controller = Get.find<DevicesController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  Future<void> _revoke(TrustedDevice device) async {
    final isConfirmed = await showZlConfirmSheet(
      context,
      title: DeviceCopy.revokeSheetTitle,
      body: DeviceCopy.revokeSheetBody,
      confirmLabel: DeviceCopy.revokeConfirm,
      isDestructive: true,
    );
    if (!isConfirmed || !mounted) return;
    await _askPin((pin) => _controller.revoke(device, pin));
  }

  Future<void> _revokeOthers() async {
    final isConfirmed = await showZlConfirmSheet(
      context,
      title: DeviceCopy.revokeOthersSheetTitle,
      body: DeviceCopy.revokeOthersSheetBody,
      confirmLabel: DeviceCopy.revokeConfirm,
      isDestructive: true,
    );
    if (!isConfirmed || !mounted) return;
    await _askPin(_controller.revokeOthers);
  }

  Future<void> _askPin(Future<bool> Function(String pin) submit) {
    _controller.resetPin();
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            _DevicePinScreen(controller: _controller, submit: submit),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: DeviceCopy.title),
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
    final current = _controller.items
        .where((device) => device.isCurrent)
        .toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4,
      ),
      children: [
        for (var i = 0; i < current.length; i++)
          _currentRow(current[i]).zlEnter(context, index: i),
        if (others.isEmpty)
          const ZlEmptyState(
            icon: ZlIcons.phone,
            title: DeviceCopy.emptyTitle,
            body: DeviceCopy.emptyBody,
          ).zlEnter(context, index: 1)
        else ...[
          for (var i = 0; i < others.length; i++)
            KeyedSubtree(
              key: ValueKey(others[i].id),
              child: _DeviceRow(
                device: others[i],
                onRevoke: () => _revoke(others[i]),
              ).zlEnter(context, index: i + 1),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZlSpace.gutter,
              ZlSpace.s4,
              ZlSpace.gutter,
              0,
            ),
            child: ZlButton(
              label: DeviceCopy.revokeOthers,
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
            padding: const EdgeInsets.symmetric(
              horizontal: ZlSpace.gutter,
              vertical: ZlSpace.s2,
            ),
            child: ZlNotice(
              message: device.notice!,
              tone: ZlNoticeTone.warning,
            ),
          ),
      ],
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.device, this.onRevoke});

  final TrustedDevice device;
  final VoidCallback? onRevoke;

  String get _platform => switch (device.platform) {
    DevicePlatform.ios => DeviceCopy.platformIos,
    DevicePlatform.android => DeviceCopy.platformAndroid,
  };

  Widget _trailing(BuildContext context) {
    if (device.isCurrent) {
      return const ZlBadge(label: DeviceCopy.thisDevice, tone: ZlBadgeTone.brand);
    }
    return Semantics(
      button: true,
      label: '${DeviceCopy.revoke} ${device.name}',
      excludeSemantics: true,
      child: ZlPressable.text(
        onTap: onRevoke,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Center(
            child: Text(
              DeviceCopy.revoke,
              style: context.type.bodyMedium.copyWith(
                color: context.colors.danger,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lastSeen = DeviceCopy.lastSeen(
      DateTime.now().difference(device.lastSeen),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      child: ZlListRow(
        title: device.name,
        subtitle: '$_platform · $lastSeen',
        leading: const ZlRowIcon(ZlIcons.phone),
        trailing: _trailing(context),
      ),
    );
  }
}

class _DevicePinScreen extends StatelessWidget {
  const _DevicePinScreen({required this.controller, required this.submit});

  final DevicesController controller;
  final Future<bool> Function(String pin) submit;

  Future<void> _onCompleted(BuildContext context, String pin) async {
    final isDone = await submit(pin);
    if (isDone && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlPinScaffold(
        title: DeviceCopy.pinTitle,
        subtitle: DeviceCopy.pinBody,
        error: controller.pinError.value,
        errorSignal: controller.pinErrorCount.value,
        isLoading: controller.isConfirming.value,
        onCompleted: (pin) => _onCompleted(context, pin),
      ),
    );
  }
}
