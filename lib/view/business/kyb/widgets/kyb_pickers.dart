import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_pickers.dart';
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
    searchPlaceholder: isSearchable ? Copy.search : null,
  );
  if (picked == null) return;
  ZlHaptics.selectionChanged();
  onPicked(picked.id);
}
