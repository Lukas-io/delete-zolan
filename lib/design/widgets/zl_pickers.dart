import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_option_sheet.dart';
import 'package:zolan/model/common/zl_country.dart';

Future<ZlCountry?> showZlCountrySheet(
  BuildContext context, {
  required String title,
  ZlCountry? selected,
  bool showsDial = false,
}) {
  return showZlOptionSheet<ZlCountry>(
    context,
    title: title,
    options: ZlCountries.to.all,
    labelOf: (country) => showsDial ? context.strings.commonCountryWithDial(country.name, country.dial) : country.name,
    selected: selected,
    searchPlaceholder: context.strings.commonSearch,
    leadingOf: (country) => ZlFlag(asset: country.flagAsset, size: ZlSize.flagRow),
  );
}
