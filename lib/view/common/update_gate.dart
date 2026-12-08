import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/security/zl_device_signals.dart';
import 'package:zolan/core/services/zl_external_links.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_notice_banner.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';

class ZlUpdateGate extends StatelessWidget {
  const ZlUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ZlRemoteConfig>() || !Get.isRegistered<ZlDeviceSignals>()) return child;
    final config = Get.find<ZlRemoteConfig>();
    final signals = Get.find<ZlDeviceSignals>();
    return Obx(() {
      final needsUpdate = config.needsUpdate;
      final isBlocked = needsUpdate || config.isMaintenance;
      final messages = _bannerMessages(context, config, signals);
      return Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            excluding: isBlocked,
            child: Offstage(
              offstage: isBlocked,
              child: _Banners(messages: messages, child: child),
            ),
          ),
          if (isBlocked)
            Positioned.fill(child: needsUpdate ? _UpdateScreen(url: config.updateUrl) : const _MaintenanceScreen()),
        ],
      );
    });
  }

  List<String> _bannerMessages(BuildContext context, ZlRemoteConfig config, ZlDeviceSignals signals) {
    final level = signals.bannerLevel.value;
    return [
      if (level != null) context.strings.guardIntegrityBanner(level.name),
      if (signals.isRestrictedByServer.value) context.strings.guardRestrictedBanner,
      if (config.notice != null) config.notice!,
    ];
  }
}

class _Banners extends StatelessWidget {
  const _Banners({required this.messages, required this.child});

  final List<String> messages;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final hasBanners = messages.isNotEmpty;
    return Column(
      children: [
        _BannerStack(messages: messages),
        Expanded(
          child: MediaQuery.removePadding(context: context, removeTop: hasBanners, child: child),
        ),
      ],
    );
  }
}

class _BannerStack extends StatelessWidget {
  const _BannerStack({required this.messages});

  final List<String> messages;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) return const SizedBox.shrink();
    return Material(
      color: context.colors.surface0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s2),
          child: Column(
            children: [
              for (final message in messages)
                Padding(
                  padding: const EdgeInsets.only(bottom: ZlSpace.s1),
                  child: ZlNoticeBanner(message: message, tone: ZlNoticeTone.warning),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpdateScreen extends StatelessWidget {
  const _UpdateScreen({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      body: ZlStateCard(
        title: context.strings.guardUpdateTitle,
        body: context.strings.guardUpdateBody,
        icon: ZlIcons.lock,
        actionLabel: url == null ? null : context.strings.guardUpdateAction,
        onAction: url == null ? null : () => ZlExternalLinks.open(url!),
      ),
    );
  }
}

class _MaintenanceScreen extends StatelessWidget {
  const _MaintenanceScreen();

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      body: ZlStateCard(
        title: context.strings.guardMaintenanceTitle,
        body: context.strings.guardMaintenanceBody,
        icon: ZlIcons.warning,
      ),
    );
  }
}
