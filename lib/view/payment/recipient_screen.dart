import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_sliver_fade_in.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_recipients_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/router/payment_routes.dart';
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
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/view/payment/widgets/payment_search_field.dart';
import 'package:zolan/view/payment/widgets/payment_sheets.dart';
import 'package:zolan/core/l10n/zl_recipient_labels.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class RecipientScreen extends StatefulWidget {
  const RecipientScreen({super.key});

  @override
  State<RecipientScreen> createState() => _RecipientScreenState();
}

class _RecipientScreenState extends State<RecipientScreen> {
  final PaymentRecipientsController _recipients = Get.find<PaymentRecipientsController>();

  @override
  void initState() {
    super.initState();
    Get.find<ZlMoneyGuard>().prefetch();
  }

  Future<void> _newRecipient() async {
    final channels = await _recipients.paymentTypes();
    if (!mounted) return;
    final channel = await showPaymentTypeSheet(context, channels: channels);
    if (channel == null || !mounted) return;
    if (!await ZlMoneyNav.allows(context, GuardedAction.send, channel: channel) || !mounted) return;
    await _open(
      channel == PaymentChannel.bank
          ? PaymentRoutes.currencyOf(channel.code)
          : PaymentRoutes.recipientDetailsOf(channel.code),
    );
  }

  Future<void> _pick(Beneficiary beneficiary) async {
    ZlHaptics.selectionChanged();
    if (!await ZlMoneyNav.allows(context, GuardedAction.send, channel: beneficiary.channel) || !mounted) return;
    _recipients.select(beneficiary);
    await _open(PaymentRoutes.amountOf(beneficiary.channel.code));
  }

  Future<void> _open(String route) async {
    await context.push(route);
    _recipients.select(null);
    await _recipients.load(isQuiet: true);
  }

  void _pickCurrency(Currency? currency) {
    ZlHaptics.selectionChanged();
    _recipients.pickRecipientCurrency(currency);
  }

  Future<void> _more(Beneficiary beneficiary) async {
    final isRemoved = await showRecipientMoreSheet(context);
    if (isRemoved != true || !mounted) return;
    ZlHaptics.warning();
    _recipients.beginRemoval(beneficiary);
    await Future<void>.delayed(ZlMotion.of(context, ZlMotion.quick));
    await _recipients.remove(beneficiary);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(showsBack: false),
      body: Obx(() {
        final state = _recipients.recipientsState.value;
        final visible = state == LoadState.loaded ? _recipients.filteredRecipients : const <Beneficiary>[];
        return ZlPullRefresh(
          onRefresh: _recipients.load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(child: _header(context)),
              if (visible.isNotEmpty)
                ZlSliverFadeIn(sliver: _list(context, visible))
              else
                SliverFillRemaining(hasScrollBody: false, child: _placeholder(state)),
            ],
          ),
        );
      }),
    );
  }

  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _gutter(ZlLargeTitle(context.strings.paymentRecipientTitle, style: context.type.h4).zlEnter(context)),
        const SizedBox(height: ZlSpace.group),
        if (_recipients.recipients.isNotEmpty) ...[
          _gutter(
            ZlButton(
              label: context.strings.paymentSendToNewRecipient,
              leading: ZlIcons.plus,
              variant: ZlButtonVariant.outlined,
              onPressed: _newRecipient,
            ),
          ),
          const SizedBox(height: ZlSpace.s6),
        ],
        _gutter(PaymentSearchField(onChanged: (value) => _recipients.query.value = value)),
        if (_recipients.hasRecipientCurrencyFilter) ...[const SizedBox(height: ZlSpace.s4), _currencyFilters()],
        const SizedBox(height: ZlSpace.s6),
      ],
    );
  }

  Widget _gutter(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      child: child,
    );
  }

  Widget _currencyFilters() {
    final selected = _recipients.activeRecipientCurrency;
    return SizedBox(
      height: ZlSize.chip,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          ZlChip(
            label: context.strings.paymentAllCurrencies,
            style: selected == null ? ZlChipStyle.active : ZlChipStyle.outlined,
            onTap: () => _pickCurrency(null),
          ),
          for (final currency in _recipients.recipientCurrencies) ...[
            const SizedBox(width: ZlSpace.s3),
            ZlChip(
              label: currency.code,
              leading: ZlFlag.currency(currency),
              style: selected == currency ? ZlChipStyle.active : ZlChipStyle.outlined,
              onTap: () => _pickCurrency(currency),
            ),
          ],
        ],
      ),
    );
  }

  Widget _placeholder(LoadState state) {
    return switch (state) {
      LoadState.failed => ZlStateCard(onAction: _recipients.load),
      LoadState.loaded => Padding(
        padding: const EdgeInsets.only(bottom: ZlSpace.s6, left: ZlSpace.gutter, right: ZlSpace.gutter),
        child: Center(
          child: ZlEmptyState(
            title: context.strings.paymentNoRecipientTitle,
            body: context.strings.paymentNoRecipientBody,
            actionLabel: context.strings.paymentSendToNewRecipient,
            onAction: _newRecipient,
          ),
        ),
      ),
      _ => const ZlContentSpinner(),
    };
  }

  Widget _list(BuildContext context, List<Beneficiary> visible) {
    return SliverPadding(
      padding: const EdgeInsets.only(left: ZlSpace.gutter, right: ZlSpace.gutter, bottom: ZlSpace.s6),
      sliver: SliverList.list(
        children: [
          Text(
            context.strings.paymentAllRecipients,
            style: context.type.bodyMedium.copyWith(color: context.colors.ink),
          ),
          const SizedBox(height: ZlSpace.s2h),
          for (var i = 0; i < visible.length; i++)
            ZlPresence(
              isVisible: !_recipients.removing.contains(visible[i].id),
              axis: Axis.vertical,
              child: _RecipientTile(
                beneficiary: visible[i],
                onTap: () => _pick(visible[i]),
                onMore: () => _more(visible[i]),
              ).zlEnter(context, index: i),
            ),
        ],
      ),
    );
  }
}

class _RecipientTile extends StatelessWidget {
  const _RecipientTile({required this.beneficiary, required this.onTap, required this.onMore});

  final Beneficiary beneficiary;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final recipient = PaymentRecipient.fromBeneficiary(beneficiary);
    return ZlListRow(
      title: beneficiary.name,
      subtitle: context.strings.recipientShortSubtitle(recipient),
      isTitleMedium: true,
      leading: ZlAvatar(initials: ZlFormat.initials(recipient.name), badgeAsset: recipient.payout.flagAsset),
      trailing: Semantics(
        button: true,
        label: context.strings.paymentMoreTitle,
        excludeSemantics: true,
        child: ZlPressable.text(
          onTap: onMore,
          child: Padding(
            padding: const EdgeInsets.all(ZlSpace.s1),
            child: ZlIcon(ZlIcons.platformMore, size: ZlSize.iconField, color: context.colors.inkSubtle),
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}
