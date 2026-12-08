import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/widgets/zl_option_sheet.dart';
import 'package:zolan/model/business/business_option.dart';

Future<void> pickKybOption(
  BuildContext context, {
  required String title,
  required List<BusinessOption> options,
  required String? selectedId,
  required ValueChanged<String> onPicked,
  bool isSearchable = false,
}) async {
  final picked = await showZlOptionSheet<BusinessOption>(
    context,
    title: title,
    options: options,
    labelOf: (option) => option.label,
    selected: options.where((option) => option.id == selectedId).firstOrNull,
    searchPlaceholder: isSearchable ? context.strings.commonSearch : null,
  );
  if (picked == null) return;
  onPicked(picked.id);
}
