import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_palette.dart';
import 'package:zolan/design/theme/zl_shadows.dart';
import 'package:zolan/design/theme/zl_type.dart';

extension ZlThemeContext on BuildContext {
  ZlPalette get colors => Theme.of(this).extension<ZlPalette>()!;

  ZlType get type => Theme.of(this).extension<ZlType>()!;

  ZlShadows get shadows => Theme.of(this).extension<ZlShadows>()!;

  bool get reducesMotion => MediaQuery.disableAnimationsOf(this);
}
