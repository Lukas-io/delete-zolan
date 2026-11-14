import 'package:flutter/material.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';

Future<ZlDialCode?> showSignupCountrySheet(BuildContext context, {ZlDialCode? selected}) {
  return showZlSheet<ZlDialCode>(
    context,
    title: AuthSignupCopy.countrySheetTitle,
    builder: (sheetContext) => _CountryList(
      options: ZlDialCode.all,
      selected: selected,
      titleOf: (option) => option.country,
      onPick: (option) => Navigator.of(sheetContext).pop(option),
    ),
  );
}

Future<ZlDialCode?> showSignupDialSheet(BuildContext context, {required ZlDialCode selected}) {
  return showZlSheet<ZlDialCode>(
    context,
    title: AuthSignupCopy.dialSheetTitle,
    builder: (sheetContext) =>
        _SearchableCountryList(selected: selected, onPick: (option) => Navigator.of(sheetContext).pop(option)),
  );
}

class _SearchableCountryList extends StatefulWidget {
  const _SearchableCountryList({required this.selected, required this.onPick});

  final ZlDialCode selected;
  final ValueChanged<ZlDialCode> onPick;

  @override
  State<_SearchableCountryList> createState() => _SearchableCountryListState();
}

class _SearchableCountryListState extends State<_SearchableCountryList> {
  String _query = '';

  List<ZlDialCode> get _matches {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return ZlDialCode.all;
    return ZlDialCode.all
        .where((option) => option.country.toLowerCase().contains(query) || option.dial.contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZlTextField(
          placeholder: AuthSignupCopy.searchPlaceholder,
          leading: ZlIcon(ZlIcons.search, size: ZlSize.iconField, color: context.colors.inkPlaceholder),
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.search,
          textCapitalization: TextCapitalization.none,
          autocorrect: false,
          enableSuggestions: false,
          showsClear: true,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: ZlSpace.s3),
        _CountryList(
          options: _matches,
          selected: widget.selected,
          titleOf: (option) => AuthSignupCopy.dialRowTitle(option.country, option.dial),
          onPick: widget.onPick,
        ),
      ],
    );
  }
}

class _CountryList extends StatelessWidget {
  const _CountryList({required this.options, required this.selected, required this.titleOf, required this.onPick});

  final List<ZlDialCode> options;
  final ZlDialCode? selected;
  final String Function(ZlDialCode option) titleOf;
  final ValueChanged<ZlDialCode> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < options.length; i++)
          _CountryRow(
            title: titleOf(options[i]),
            flagAsset: options[i].flagAsset,
            isSelected: options[i] == selected,
            showsDivider: i < options.length - 1,
            onTap: () => onPick(options[i]),
          ),
      ],
    );
  }
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({
    required this.title,
    required this.flagAsset,
    required this.isSelected,
    required this.showsDivider,
    required this.onTap,
  });

  final String title;
  final String flagAsset;
  final bool isSelected;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ZlPressable.row(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
        decoration: BoxDecoration(
          border: showsDivider ? Border(bottom: BorderSide(color: context.colors.line)) : null,
        ),
        child: Row(
          children: [
            ZlFlag(asset: flagAsset, size: ZlSize.flagRow),
            const SizedBox(width: ZlSpace.s3),
            Expanded(child: Text(title, style: context.type.bodyBold)),
            ZlCheckbox(isChecked: isSelected),
          ],
        ),
      ),
    );
  }
}
