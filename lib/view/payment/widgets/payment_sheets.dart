import 'package:flutter/material.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/view/payment/widgets/payment_search_field.dart';

class PaymentOption<T> {
  const PaymentOption({
    required this.label,
    required this.value,
    this.flagAsset,
  });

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
      onPick: (value) => Navigator.of(sheetContext).pop(value),
    ),
  );
}

class _OptionList<T> extends StatefulWidget {
  const _OptionList({
    required this.options,
    required this.selected,
    required this.hasSearch,
    required this.onPick,
  });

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
          PaymentSearchField(
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: ZlSpace.s3),
        ],
        if (_visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ZlSpace.s6),
            child: Text(
              PaymentCopy.noMatches,
              textAlign: TextAlign.center,
              style: context.type.bodyMedium.copyWith(
                color: context.colors.inkSubtle,
              ),
            ),
          ),
        for (final option in _visible)
          _OptionRow(
            option: option,
            isDense: widget.hasSearch,
            isSelected: option.value == widget.selected,
            onTap: () => widget.onPick(option.value),
          ),
      ],
    );
  }
}

class _OptionRow<T> extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.isDense,
    required this.isSelected,
    required this.onTap,
  });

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
          padding: EdgeInsets.symmetric(
            vertical: isDense ? ZlSpace.s3 : ZlSpace.s4,
          ),
          child: Row(
            children: [
              if (option.flagAsset != null) ...[
                ZlFlag(asset: option.flagAsset!, size: ZlSize.flagRow),
                const SizedBox(width: ZlSpace.s3),
              ],
              Expanded(
                child: Text(option.label, style: context.type.bodyLgMedium),
              ),
              ZlCheckbox(isChecked: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceRow extends StatelessWidget {
  const _BalanceRow({
    required this.wallet,
    required this.isSelected,
    required this.onTap,
  });

  final Wallet wallet;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${wallet.currency.name}, ${wallet.balance.formatted}',
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
            child: Row(
              children: [
                ZlFlag.currency(wallet.currency, size: ZlSize.flagLeading),
                const SizedBox(width: ZlSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(wallet.currency.name, style: type.bodyBold),
                      Text(
                        wallet.balance.formatted,
                        style: type.bodyMedium.copyWith(color: c.inkSubtle),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ZlSpace.s3),
                ZlCheckbox(isChecked: isSelected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<Currency?> showBalanceSheet(
  BuildContext context, {
  required List<Wallet> wallets,
  required Currency selected,
}) {
  return showZlSheet<Currency>(
    context,
    title: PaymentCopy.selectBalanceTitle,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final wallet in wallets)
          _BalanceRow(
            wallet: wallet,
            isSelected: wallet.currency == selected,
            onTap: () => Navigator.of(sheetContext).pop(wallet.currency),
          ),
      ],
    ),
  );
}

Future<bool?> showRecipientMoreSheet(BuildContext context) {
  return showZlSheet<bool>(
    context,
    title: PaymentCopy.moreTitle,
    builder: (sheetContext) {
      final c = sheetContext.colors;
      return ZlListRow(
        title: PaymentCopy.removeRecipientTitle,
        subtitle: PaymentCopy.removeRecipientBody,
        showsChevron: false,
        leading: ZlRowIcon(
          ZlIcons.removeCircle,
          color: c.dangerAction,
          background: c.dangerSoft,
        ),
        onTap: () => Navigator.of(sheetContext).pop(true),
      );
    },
  );
}
