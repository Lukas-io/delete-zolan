import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/wallet/bank_account_form_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/load_state.dart';

Future<String?> showBankPickerSheet(BuildContext context, BankAccountFormController form) {
  return showZlSheet<String>(
    context,
    title: context.strings.withdrawSelectBankTitle,
    builder: (sheetContext) => _BankPicker(form: form, onPick: (bank) => Navigator.of(sheetContext).pop(bank)),
  );
}

class _BankPicker extends StatefulWidget {
  const _BankPicker({required this.form, required this.onPick});

  final BankAccountFormController form;
  final ValueChanged<String> onPick;

  @override
  State<_BankPicker> createState() => _BankPickerState();
}

class _BankPickerState extends State<_BankPicker> {
  static const double _stateHeight = 220;

  String _query = '';

  List<String> get _matches {
    final needle = _query.trim().toLowerCase();
    return [
      for (final bank in widget.form.banks)
        if (bank.toLowerCase().contains(needle)) bank,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZlTextField(
          placeholder: context.strings.withdrawSearchBank,
          sensitivity: ZlFieldSensitivity.free,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          enableSuggestions: false,
          showsClear: true,
          onChanged: (value) => setState(() => _query = value),
          leading: ZlIcon(ZlIcons.search, size: ZlSize.iconField, color: context.colors.inkPlaceholder),
        ),
        const SizedBox(height: ZlSpace.s2),
        Obx(() {
          // TODO(design) N31: loading, error and no result states of the bank list
          final state = widget.form.banksState.value;
          if (state == LoadState.failed && widget.form.banks.isEmpty) {
            return SizedBox(
              height: _stateHeight,
              child: ZlStateCard(title: context.strings.withdrawBanksFailed, onAction: widget.form.loadBanks),
            );
          }
          if (widget.form.banks.isEmpty) return const SizedBox(height: _stateHeight, child: ZlContentSpinner());
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final bank in _matches) _BankRow(name: bank, onTap: () => widget.onPick(bank))],
          );
        }),
      ],
    );
  }
}

class _BankRow extends StatelessWidget {
  const _BankRow({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ZlPressable.row(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
        child: Text(name, style: context.type.bodyMedium),
      ),
    );
  }
}
