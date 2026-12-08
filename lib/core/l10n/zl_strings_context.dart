import 'package:flutter/widgets.dart';
import 'package:zolan/l10n/zl_strings.dart';

extension ZlStringsContext on BuildContext {
  ZlStrings get strings => ZlStrings.of(this);
}
