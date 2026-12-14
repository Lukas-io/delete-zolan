import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_presence.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/view/home/widgets/home_assets.dart';

class HomeBarActions extends StatelessWidget {
  const HomeBarActions({
    super.key,
    required this.hasUnread,
    required this.onRewards,
    required this.onSupport,
    required this.onNotifications,
  });

  final bool hasUnread;
  final VoidCallback onRewards;
  final VoidCallback onSupport;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RewardsChip(onTap: onRewards),
        const SizedBox(width: ZlSpace.s1),
        _BarIcon(icon: ZlIcons.headset, label: context.strings.homeSupport, onTap: onSupport),
        _BarIcon(
          icon: ZlIcons.bell,
          label: context.strings.homeNotificationsTitle,
          onTap: onNotifications,
          hasDot: hasUnread,
        ),
      ],
    );
  }
}

class _RewardsChip extends StatelessWidget {
  const _RewardsChip({required this.onTap});

  static const double height = 28;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: context.strings.homeRewards,
      excludeSemantics: true,
      child: ZlPressable(
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s2),
          decoration: ShapeDecoration(color: c.brandSoft, shape: const StadiumBorder()),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(HomeAssets.rewardsChip, width: ZlSize.iconNote, height: ZlSize.iconNote),
              const SizedBox(width: ZlSpace.s1),
              Text(context.strings.homeRewards, style: context.type.smallMedium.copyWith(color: c.brandPressed)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarIcon extends StatelessWidget {
  const _BarIcon({required this.icon, required this.label, required this.onTap, this.hasDot = false});

  final ZlIcons icon;
  final String label;
  final VoidCallback onTap;
  final bool hasDot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: ZlPressable.text(
        onTap: onTap,
        child: SizedBox.square(
          dimension: ZlSize.leading,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ZlIcon(icon, size: ZlSize.iconBar, color: c.ink),
              Positioned(
                right: ZlSpace.s3,
                top: ZlSpace.s3,
                child: ZlPresence(
                  isVisible: hasDot,
                  child: Container(
                    width: ZlSpace.s2,
                    height: ZlSpace.s2,
                    decoration: BoxDecoration(color: c.dangerAction, shape: BoxShape.circle),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
