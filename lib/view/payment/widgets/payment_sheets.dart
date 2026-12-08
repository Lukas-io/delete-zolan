import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_divider.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/view/payment/widgets/channel_row.dart';
import 'package:zolan/view/payment/widgets/payment_search_field.dart';

class PaymentOption<T> {
  const PaymentOption({required this.label, required this.value, this.flagAsset});

  final String label;
  final T value;
  final String? flagAsset;
}

Future<T?> showPaymentOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<PaymentOption<T>> options,
  required T? selected,
  bool hasSearch = false,
}) {
  return showZlSheet<T>(
    context,
    title: title,
    builder: (sheetContext) => _OptionList<T>(
      options: options,
      selected: selected,
      hasSearch: hasSearch,
      onPick: (value) {
        ZlHaptics.selectionChanged();
        Navigator.of(sheetContext).pop(value);
      },
    ),
  );
}

class _OptionList<T> extends StatefulWidget {
  const _OptionList({required this.options, required this.selected, required this.hasSearch, required this.onPick});

  final List<PaymentOption<T>> options;
  final T? selected;
  final bool hasSearch;
  final ValueChanged<T> onPick;

  @override
  State<_OptionList<T>> createState() => _OptionListState<T>();
}

class _OptionListState<T> extends State<_OptionList<T>> {
  String _query = '';

  List<PaymentOption<T>> get _visible {
    final needle = _query.trim().toLowerCase();
    if (needle.isEmpty) return widget.options;
    return [
      for (final option in widget.options)
        if (option.label.toLowerCase().contains(needle)) option,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.hasSearch) ...[
          PaymentSearchField(onChanged: (value) => setState(() => _query = value)),
          const SizedBox(height: ZlSpace.s3),
        ],
        if (_visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ZlSpace.s6),
            child: Text(
              context.strings.paymentNoMatches,
              textAlign: TextAlign.center,
              style: context.type.bodyMedium.copyWith(color: context.colors.inkSubtle),
            ),
          ),
        for (var i = 0; i < _visible.length; i++) ...[
          if (i > 0) const ZlDivider(),
          _OptionRow(
            option: _visible[i],
            isDense: widget.hasSearch,
            isSelected: _visible[i].value == widget.selected,
            onTap: () => widget.onPick(_visible[i].value),
          ),
        ],
      ],
    );
  }
}

class _OptionRow<T> extends StatelessWidget {
  const _OptionRow({required this.option, required this.isDense, required this.isSelected, required this.onTap});

  final PaymentOption<T> option;
  final bool isDense;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: option.label,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isDense ? ZlSpace.s3 : ZlSpace.s4),
          child: Row(
            children: [
              if (option.flagAsset != null) ...[
                ZlFlag(asset: option.flagAsset!, size: ZlSize.flagRow),
                const SizedBox(width: ZlSpace.s3),
              ],
              Expanded(child: Text(option.label, style: context.type.bodyLgMedium)),
              ZlCheckbox(isChecked: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}

Future<Currency?> showBalanceSheet(BuildContext context, {required List<Wallet> wallets}) {
  return showZlSheet<Currency>(
    context,
    title: context.strings.paymentSelectBalanceTitle,
    builder: (sheetContext) {
      final cash = [
        for (final wallet in wallets)
          if (wallet.currency.isFiat) wallet,
      ];
      final stablecoins = [
        for (final wallet in wallets)
          if (wallet.currency.isStablecoin) wallet,
      ];
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._balanceGroup(sheetContext, context.strings.paymentCashGroup, cash),
          ..._balanceGroup(sheetContext, context.strings.paymentStablecoinGroup, stablecoins),
        ],
      );
    },
  );
}

List<Widget> _balanceGroup(BuildContext sheetContext, String title, List<Wallet> wallets) {
  if (wallets.isEmpty) return const [];
  return [
    Padding(
      padding: const EdgeInsets.only(bottom: ZlSpace.s1),
      child: Text(title, style: sheetContext.type.bodyMedium.copyWith(color: sheetContext.colors.inkSubtle)),
    ),
    for (var i = 0; i < wallets.length; i++)
      ZlListRow(
        title: wallets[i].currency.name,
        subtitle: wallets[i].balance.formatted,
        leading: ZlFlag.currency(wallets[i].currency, size: ZlSize.flagLeading),
        showsDivider: true,
        onTap: () => Navigator.of(sheetContext).pop(wallets[i].currency),
      ),
    const SizedBox(height: ZlSpace.s3),
  ];
}

Future<bool?> showRecipientMoreSheet(BuildContext context) {
  return showZlSheet<bool>(
    context,
    title: context.strings.paymentMoreTitle,
    builder: (sheetContext) {
      final c = sheetContext.colors;
      return ZlListRow(
        title: context.strings.paymentRemoveRecipientTitle,
        subtitle: context.strings.paymentRemoveRecipientBody,
        showsChevron: false,
        leading: ZlRowIcon(ZlIcons.removeCircle, color: c.dangerAction, background: c.dangerSoft),
        onTap: () => Navigator.of(sheetContext).pop(true),
      );
    },
  );
}

Future<PaymentChannel?> showPaymentTypeSheet(BuildContext context, {required List<PaymentChannel> channels}) {
  return showZlSheet<PaymentChannel>(
    context,
    title: context.strings.paymentPaymentTypeTitle,
    builder: (sheetContext) {
      final guard = Get.find<ZlMoneyGuard>();
      return Obx(() {
        final disabled = guard.disabledChannelsFor(GuardedAction.send);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final channel in channels)
              ChannelRow(
                channel: channel,
                isDisabled: disabled.contains(channel),
                onTap: () {
                  ZlHaptics.selectionChanged();
                  Navigator.of(sheetContext).pop(channel);
                },
              ),
          ],
        );
      });
    },
  );
}
