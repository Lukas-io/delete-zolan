import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/referral/referral_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_copy_action.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_share_origin.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/referral/referral.dart';
import 'package:zolan/core/services/zl_share.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReferralController>();
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: Obx(() {
        final summary = controller.summary.value;
        final state = controller.state.value;
        return ZlHandoff(
          value: summary == null ? state : LoadState.loaded,
          child: summary != null
              ? _Content(summary: summary)
              : state == LoadState.failed
              ? ZlStateCard(title: context.strings.referralLoadFailed, onAction: controller.load)
              : const ZlContentSpinner(),
        );
      }),
      bottom: Obx(() {
        final summary = controller.summary.value;
        if (summary == null) return const SizedBox.shrink();
        return Builder(
          builder: (buttonContext) => ZlButton(
            label: context.strings.referralShareLink,
            onPressed: () => ZlShare.text(
              context.strings.referralShareMessage(summary.code, summary.link),
              origin: zlShareOriginOf(buttonContext),
            ),
          ),
        );
      }),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.summary});

  final ReferralSummary summary;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s6),
      children: [
        _Hero(summary: summary).zlEnter(context),
        const SizedBox(height: ZlSpace.s4),
        _Stats(summary: summary).zlEnter(context, index: 1),
        const SizedBox(height: ZlSpace.group),
        ZlSectionHeader(title: context.strings.referralHistory),
        if (summary.referrals.isEmpty)
          ZlEmptyState(
            title: context.strings.referralEmptyTitle,
            body: context.strings.referralEmptyBody,
            height: ZlSize.emptyBlock,
          )
        else
          for (var i = 0; i < summary.referrals.length; i++)
            _ReferralRow(
              referral: summary.referrals[i],
              showsDivider: i < summary.referrals.length - 1,
            ).zlEnter(context, index: i + 2),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.summary});

  final ReferralSummary summary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(ZlSpace.s4),
      decoration: BoxDecoration(color: c.banner, borderRadius: BorderRadius.circular(ZlRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.strings.referralHeroTitle(ZlFormat.symbolAmount(summary.maxReward)),
            textAlign: TextAlign.center,
            style: context.type.h4.copyWith(color: c.onBrand),
          ),
          const SizedBox(height: ZlSpace.s2),
          Text(
            context.strings.referralHeroBody,
            textAlign: TextAlign.center,
            style: context.type.body.copyWith(color: c.bannerMuted),
          ),
          const SizedBox(height: ZlSpace.s4),
          const Center(child: _AvatarStack()),
          const SizedBox(height: ZlSpace.s5),
          Text(context.strings.referralCodeLabel, style: context.type.small.copyWith(color: c.bannerMuted)),
          const SizedBox(height: ZlSpace.s1),
          Container(
            height: ZlSize.button,
            padding: const EdgeInsets.only(left: ZlSpace.s3, right: ZlSpace.s2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ZlRadius.md),
              border: Border.all(color: c.bannerMuted),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(summary.code, style: context.type.bodyBold.copyWith(color: c.onBrand)),
                ),
                _CopyPill(code: summary.code),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// TODO(design): N55 avatar images, reward currency, loading and error states of the referral screen
class _AvatarStack extends StatelessWidget {
  const _AvatarStack();

  static const double _size = 72;
  static const double _overlap = 56;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: _size,
      width: _size + 2 * _overlap,
      child: Stack(
        children: [
          for (var i = 0; i < 3; i++)
            Positioned(
              left: i * _overlap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: c.banner, width: 2),
                ),
                child: const ZlAvatar(icon: ZlIcons.user, size: _size),
              ),
            ),
        ],
      ),
    );
  }
}

class _CopyPill extends StatelessWidget {
  const _CopyPill({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlCopyAction(
      value: code,
      builder: (context, isCopied, copy) => Semantics(
        button: true,
        label: context.strings.referralCopyLabel,
        excludeSemantics: true,
        child: ZlPressable.text(
          onTap: copy,
          child: Container(
            height: ZlSize.chip,
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
            decoration: ShapeDecoration(color: c.brand, shape: const StadiumBorder()),
            alignment: Alignment.center,
            child: ZlSwap(
              value: isCopied,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZlIcon(isCopied ? ZlIcons.check : ZlIcons.copy, size: ZlSize.iconNote, color: c.onBrand),
                  const SizedBox(width: ZlSpace.s1),
                  Text(
                    isCopied ? context.strings.referralCopiedLabel : context.strings.referralCopyLabel,
                    style: context.type.smallMedium.copyWith(color: c.onBrand),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.summary});

  final ReferralSummary summary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(ZlSpace.s4),
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(ZlRadius.card),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${summary.signups}', textAlign: TextAlign.center, style: context.type.h3),
          Text(
            context.strings.referralSignups,
            textAlign: TextAlign.center,
            style: context.type.smallMedium.copyWith(color: c.inkSubtle),
          ),
          const SizedBox(height: ZlSpace.s3),
          Divider(height: 1, color: c.line),
          ZlDetailRow(
            label: context.strings.referralEarnings,
            value: summary.earnings.formatted,
            showsDivider: false,
            valueColor: c.ink,
          ),
        ],
      ),
    );
  }
}

class _ReferralRow extends StatelessWidget {
  const _ReferralRow({required this.referral, required this.showsDivider});

  final Referral referral;
  final bool showsDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlListRow(
      leading: ZlAvatar(initials: ZlFormat.initials(referral.name)),
      title: referral.name,
      subtitle: ZlFormat.date(referral.joinedAt),
      trailing: Text(ZlFormat.signedMoney(referral.reward), style: context.type.bodyBold.copyWith(color: c.success)),
      showsDivider: showsDivider,
      isTitleMedium: true,
    );
  }
}
