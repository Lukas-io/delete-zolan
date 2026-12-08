import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/account/beneficiaries_controller.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_presence.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/core/l10n/zl_recipient_labels.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class BeneficiariesScreen extends StatefulWidget {
  const BeneficiariesScreen({super.key});

  @override
  State<BeneficiariesScreen> createState() => _BeneficiariesScreenState();
}

class _BeneficiariesScreenState extends State<BeneficiariesScreen> with ZlNoticeListener<BeneficiariesScreen> {
  static const double _emptyOffset = 28;

  final BeneficiariesController _controller = Get.find<BeneficiariesController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_controller.notice);
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  void _add() => ZlMoneyNav.startAddBeneficiary(context);

  Future<void> _showMore(Beneficiary beneficiary) async {
    ZlHaptics.holdRecognized();
    final shouldRemove = await showZlSheet<bool>(
      context,
      title: context.strings.accountBeneficiaryMoreTitle,
      builder: (sheetContext) => _MoreSheetBody(onRemove: () => Navigator.of(sheetContext).pop(true)),
    );
    if (shouldRemove != true) return;
    ZlHaptics.warning();
    await _controller.remove(beneficiary);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountBeneficiariesTitle),
      bottom: ZlButton(label: context.strings.accountAddBeneficiary, leading: ZlIcons.plus, onPressed: _add),
      body: Obx(() {
        final phase = _controller.state.value == LoadState.loaded && _controller.items.isEmpty
            ? LoadState.idle
            : _controller.state.value;
        return ZlPullRefresh(
          onRefresh: _controller.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4),
            children: [ZlHandoff(value: phase, child: _body(phase))],
          ),
        );
      }),
    );
  }

  Widget _body(LoadState phase) {
    switch (phase) {
      case LoadState.idle:
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.8 + _emptyOffset,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ZlEmptyState(
                title: context.strings.accountBeneficiariesEmptyTitle,
                body: context.strings.accountBeneficiariesEmptyBody,
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        );
      case LoadState.loading:
        return SizedBox(height: MediaQuery.sizeOf(context).height * 0.5, child: const ZlContentSpinner(size: 24));
      case LoadState.failed:
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: ZlStateCard(onAction: _controller.load),
        );
      case LoadState.loaded:
        return Column(
          children: [
            for (var i = 0; i < _controller.items.length; i++)
              KeyedSubtree(
                key: ValueKey(_controller.items[i].id),
                child: ZlPresence(
                  isVisible: !_controller.removing.contains(_controller.items[i].id),
                  axis: Axis.vertical,
                  child: _BeneficiaryRow(
                    beneficiary: _controller.items[i],
                    onMore: () => _showMore(_controller.items[i]),
                  ).zlEnter(context, index: i),
                ),
              ),
          ],
        );
    }
  }
}

class _BeneficiaryRow extends StatelessWidget {
  const _BeneficiaryRow({required this.beneficiary, required this.onMore});

  final Beneficiary beneficiary;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlPressable.row(
      onTap: null,
      onLongPress: onMore,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ZlSize.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: Row(
            children: [
              ZlAvatar(initials: beneficiary.initials, badgeAsset: beneficiary.payout.flagAsset),
              const SizedBox(width: ZlSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      beneficiary.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.bodyMedium,
                    ),
                    Text(
                      context.strings.recipientShortSubtitle(PaymentRecipient.fromBeneficiary(beneficiary)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.body.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: context.strings.accountBeneficiaryMoreTitle,
                excludeSemantics: true,
                child: ZlPressable.text(
                  onTap: onMore,
                  child: SizedBox.square(
                    dimension: 44,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ZlIcon(ZlIcons.platformMore, color: c.inkSubtle),
                    ),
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

class _MoreSheetBody extends StatelessWidget {
  const _MoreSheetBody({required this.onRemove});

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return AccountMenuRow(
      icon: ZlIcons.removeCircle,
      title: context.strings.accountRemoveRecipient,
      subtitle: context.strings.accountRemoveRecipientBody,
      isDestructive: true,
      showsDivider: false,
      showsChevron: false,
      onTap: onRemove,
    );
  }
}
