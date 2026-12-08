import 'package:flutter/widgets.dart';
import 'package:zolan/l10n/zl_strings.dart';

abstract final class ZlL10n {
  static ZlStrings strings = lookupZlStrings(const Locale('en'));

  static void bind(BuildContext context) {
    strings = ZlStrings.of(context);
  }
}
