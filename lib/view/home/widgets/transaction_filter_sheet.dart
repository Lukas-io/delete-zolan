import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_reveal.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_date_picker.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/home/date_range_option.dart';
import 'package:zolan/model/home/transaction_type_option.dart';
import 'package:zolan/model/transaction/transaction_filter.dart';
import 'package:zolan/model/transaction/transaction_filter_options.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/l10n/zl_option_labels.dart';

Future<TransactionFilter?> showTransactionFilterSheet(
  BuildContext context,
  TransactionFilter current,
  TransactionFilterOptions options,
) {
  return showZlSheet<TransactionFilter>(
    context,
    title: context.strings.transactionsFilters,
    padding: const EdgeInsets.fromLTRB(ZlSpace.s4, 0, ZlSpace.s4, ZlSpace.s6),
    builder: (sheetContext) => _FilterSheetBody(
      current: current,
      options: options,
      onApply: (filter) => Navigator.of(sheetContext).pop(filter),
    ),
  );
}

class _FilterSheetBody extends StatefulWidget {
  const _FilterSheetBody({required this.current, required this.options, required this.onApply});

  final TransactionFilter current;
  final TransactionFilterOptions options;
  final ValueChanged<TransactionFilter> onApply;

  @override
  State<_FilterSheetBody> createState() => _FilterSheetBodyState();
}

class _FilterSheetBodyState extends State<_FilterSheetBody> {
  static final DateTime _earliest = DateTime(2020);

  late Currency? _currency = widget.current.currency;
  late TransactionTypeOption _type = TransactionTypeOption.of(widget.current.type);
  late DateTime? _from = widget.current.from;
  late DateTime? _to = widget.current.to;
  late DateRangeOption _range = _rangeFor(_from, _to);
  late final TextEditingController _fromText = TextEditingController(text: _format(_from));
  late final TextEditingController _toText = TextEditingController(text: _format(_to));

  @override
  void dispose() {
    _fromText.dispose();
    _toText.dispose();
    super.dispose();
  }

  static String _format(DateTime? value) => value == null ? '' : ZlFormat.numericDate(value);

  static DateRangeOption _rangeFor(DateTime? from, DateTime? to) {
    if (from == null && to == null) return DateRangeOption.allTime;
    final now = DateTime.now();
    for (final option in [DateRangeOption.lastWeek, DateRangeOption.lastMonth]) {
      final range = option.rangeFrom(now);
      if (range != null && range.$1 == from && range.$2 == to) return option;
    }
    return DateRangeOption.custom;
  }

  List<TransactionTypeOption> get _typeOptions => [
    TransactionTypeOption.all,
    for (final type in widget.options.types) TransactionTypeOption.of(type),
  ];

  TransactionFilter get _draft => TransactionFilter(type: _type.type, currency: _currency, from: _from, to: _to);

  bool get _hasChanges {
    final current = widget.current;
    return current.currency != _currency || current.type != _type.type || current.from != _from || current.to != _to;
  }

  void _pickRange(DateRangeOption option) {
    final range = option.rangeFrom(DateTime.now());
    setState(() {
      _range = option;
      if (option != DateRangeOption.custom) {
        _from = range?.$1;
        _to = range?.$2;
      }
      _fromText.text = _format(_from);
      _toText.text = _format(_to);
    });
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final first = isFrom ? _earliest : (_from ?? _earliest);
    final last = isFrom ? (_to ?? today) : today;
    final initial = (isFrom ? _from : _to) ?? last;
    final picked = await showZlDatePicker(context, initial: initial, first: first, last: last);
    if (picked == null || !mounted) return;
    setState(() {
      _range = DateRangeOption.custom;
      if (isFrom) {
        _from = picked;
      } else {
        _to = picked;
      }
      _fromText.text = _format(_from);
      _toText.text = _format(_to);
    });
    if (isFrom && _to == null) await _pickDate(isFrom: false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(context.strings.transactionsCurrency, [
          ZlChip(
            label: context.strings.transactionsAll,
            style: _currency == null ? ZlChipStyle.selected : ZlChipStyle.outlined,
            onTap: () => setState(() => _currency = null),
          ),
          for (final currency in widget.options.currencies)
            ZlChip(
              label: currency.code,
              leading: ZlFlag.currency(currency),
              style: _currency == currency ? ZlChipStyle.selected : ZlChipStyle.outlined,
              onTap: () => setState(() => _currency = currency),
            ),
        ]),
        const SizedBox(height: ZlSpace.s4),
        _section(context.strings.transactionsType, [
          for (final option in _typeOptions)
            ZlChip(
              label: context.strings.transactionTypeLabel(option),
              style: _type == option ? ZlChipStyle.selected : ZlChipStyle.outlined,
              onTap: () => setState(() => _type = option),
            ),
        ]),
        const SizedBox(height: ZlSpace.s4),
        _section(context.strings.transactionsDate, [
          for (final option in DateRangeOption.values)
            ZlChip(
              label: context.strings.dateRangeLabel(option),
              style: _range == option ? ZlChipStyle.selected : ZlChipStyle.outlined,
              onTap: () => _pickRange(option),
            ),
        ]),
        ZlReveal(
          isVisible: _range == DateRangeOption.custom,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: ZlSpace.s4),
              ZlTextField(
                label: context.strings.transactionsFrom,
                placeholder: context.strings.transactionsDatePlaceholder,
                controller: _fromText,
                leading: ZlIcon(ZlIcons.calendar, size: ZlSize.iconField, color: c.inkPlaceholder),
                onTap: () => _pickDate(isFrom: true),
              ),
              const SizedBox(height: ZlSpace.s4),
              ZlTextField(
                label: context.strings.transactionsTo,
                placeholder: context.strings.transactionsDatePlaceholder,
                controller: _toText,
                leading: ZlIcon(ZlIcons.calendar, size: ZlSize.iconField, color: c.inkPlaceholder),
                onTap: () => _pickDate(isFrom: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: ZlSpace.s6),
        Row(
          children: [
            Expanded(
              child: ZlButton(
                label: context.strings.commonClearAll,
                variant: ZlButtonVariant.secondary,
                onPressed: () => widget.onApply(TransactionFilter.empty),
              ),
            ),
            const SizedBox(width: ZlSpace.s2h),
            Expanded(
              child: ZlButton(
                label: context.strings.transactionsApplyFilter,
                onPressed: _hasChanges ? () => widget.onApply(_draft) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _section(String title, List<Widget> chips) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.type.bodyBold),
        const SizedBox(height: ZlSpace.s3),
        Wrap(spacing: ZlSpace.s3, runSpacing: ZlSpace.s3, children: chips),
      ],
    );
  }
}
