import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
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
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/view/payment/widgets/payment_search_field.dart';
import 'package:zolan/view/payment/widgets/payment_sheets.dart';

class RecipientScreen extends StatefulWidget {
  const RecipientScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  State<RecipientScreen> createState() => _RecipientScreenState();
}

class _RecipientScreenState extends State<RecipientScreen> {
  final PaymentController _payment = Get.find<PaymentController>();

  @override
  void initState() {
    super.initState();
    if (_payment.channel.value != widget.channel) {
      _payment.start(widget.channel);
    }
  }

  void _newRecipient() {
    _payment.startNewRecipient();
    final code = widget.channel.code;
    context.push(
      widget.channel == PaymentChannel.bank
          ? PaymentRoutes.currencyOf(code)
          : PaymentRoutes.recipientDetailsOf(code),
    );
  }

  void _pick(Beneficiary beneficiary) {
    _payment.pickRecipient(beneficiary);
    context.push(PaymentRoutes.amountOf(widget.channel.code));
  }

  Future<void> _more(Beneficiary beneficiary) async {
    final isRemoved = await showRecipientMoreSheet(context);
    if (isRemoved == true) _payment.removeRecipient(beneficiary);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: Obx(() {
        final state = _payment.recipientsState.value;
        final hasSaved = _payment.recipients.isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _gutter(
              Semantics(
                header: true,
                child: Text(PaymentCopy.recipientTitle, style: context.type.h4),
              ).zlEnter(context),
            ),
            const SizedBox(height: ZlSpace.group),
            if (hasSaved) ...[
              _gutter(
                ZlButton(
                  label: PaymentCopy.sendToNewRecipient,
                  leading: ZlIcons.plus,
                  variant: ZlButtonVariant.outlined,
                  onPressed: _newRecipient,
                ),
              ),
              const SizedBox(height: ZlSpace.s6),
            ],
            _gutter(
              PaymentSearchField(
                onChanged: (value) => _payment.query.value = value,
              ),
            ),
            if (_payment.hasRecipientCurrencyFilter) ...[
              const SizedBox(height: ZlSpace.s4),
              _currencyFilters(),
            ],
            const SizedBox(height: ZlSpace.s6),
            Expanded(child: _content(context, state)),
          ],
        );
      }),
    );
  }

  Widget _gutter(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      child: child,
    );
  }

  Widget _currencyFilters() {
    final selected = _payment.activeRecipientCurrency;
    return SizedBox(
      height: ZlSize.chip,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          ZlChip(
            label: PaymentCopy.allCurrencies,
            style: selected == null ? ZlChipStyle.active : ZlChipStyle.outlined,
            onTap: () => _payment.pickRecipientCurrency(null),
          ),
          for (final currency in _payment.recipientCurrencies) ...[
            const SizedBox(width: ZlSpace.s3),
            ZlChip(
              label: currency.code,
              leading: ZlFlag.currency(currency),
              style: selected == currency ? ZlChipStyle.active : ZlChipStyle.outlined,
              onTap: () => _payment.pickRecipientCurrency(currency),
            ),
          ],
        ],
      ),
    );
  }

  Widget _content(BuildContext context, LoadState state) {
    if (state == LoadState.failed) {
      return ZlStateCard(onAction: _payment.loadRecipients);
    }
    if (state != LoadState.loaded) return const ZlContentSpinner();
    final visible = _payment.filteredRecipients;
    if (visible.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: ZlSpace.s6, left: ZlSpace.gutter, right: ZlSpace.gutter),
          child: ZlEmptyState(
            title: PaymentCopy.noRecipientTitle,
            body: PaymentCopy.noRecipientBody,
            actionLabel: _payment.recipients.isEmpty
                ? PaymentCopy.sendToNewRecipient
                : null,
            onAction: _newRecipient,
          ),
        ),
      );
    }
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.only(left: ZlSpace.gutter, right: ZlSpace.gutter, bottom: ZlSpace.s6),
      children: [
        Text(
          PaymentCopy.allRecipients,
          style: context.type.bodyMedium.copyWith(color: c.ink),
        ),
        const SizedBox(height: ZlSpace.s2h),
        for (var i = 0; i < visible.length; i++)
          _RecipientTile(
            beneficiary: visible[i],
            onTap: () => _pick(visible[i]),
            onMore: () => _more(visible[i]),
          ).zlEnter(context, index: i),
      ],
    );
  }
}

class _RecipientTile extends StatelessWidget {
  const _RecipientTile({
    required this.beneficiary,
    required this.onTap,
    required this.onMore,
  });

  final Beneficiary beneficiary;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final recipient = PaymentRecipient.fromBeneficiary(beneficiary);
    return ZlListRow(
      title: beneficiary.name,
      subtitle: recipient.shortSubtitle,
      isTitleMedium: true,
      leading: ZlAvatar(initials: ZlFormat.initials(recipient.name), badgeAsset: recipient.payout.flagAsset),
      trailing: Semantics(
        button: true,
        label: PaymentCopy.moreTitle,
        excludeSemantics: true,
        child: ZlPressable.text(
          onTap: onMore,
          child: Padding(
            padding: const EdgeInsets.all(ZlSpace.s1),
            child: ZlIcon(
              ZlIcons.platformMore,
              size: ZlSize.iconField,
              color: context.colors.inkSubtle,
            ),
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}
