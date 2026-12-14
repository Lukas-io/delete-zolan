import 'package:flutter/material.dart';

@immutable
class ZlPalette extends ThemeExtension<ZlPalette> {
  const ZlPalette({
    required this.surface0,
    required this.surface1,
    required this.surface2,
    required this.line,
    required this.lineStrong,
    required this.control,
    required this.fill,
    required this.fillPressed,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.inkPlaceholder,
    required this.inkBlack,
    required this.brand,
    required this.brandPressed,
    required this.brandAccent,
    required this.brandSoft,
    required this.brandRing,
    required this.onBrand,
    required this.success,
    required this.successStrong,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerAction,
    required this.dangerStrong,
    required this.dangerSoft,
    required this.dangerRing,
    required this.onDanger,
    required this.banner,
    required this.bannerMuted,
    required this.bannerBlue,
    required this.bannerNavy,
    required this.bannerPurple,
    required this.bannerGreen,
    required this.scrim,
  });

  // TODO(design): N12 the design sets placeholders in Neutral/400 (#B4BDCF), under AA on white, so placeholders keep inkPlaceholder
  static const ZlPalette light = ZlPalette(
    surface0: Color(0xFFFFFFFF),
    surface1: Color(0xFFFFFFFF),
    surface2: Color(0xFFF3F5F9),
    line: Color(0xFFE9ECF3),
    lineStrong: Color(0xFFD8DDE8),
    control: Color(0xFFB4BDCF),
    fill: Color(0xFFF3F5F9),
    fillPressed: Color(0xFFE9ECF3),
    ink: Color(0xFF1D2940),
    inkMuted: Color(0xFF4B5364),
    inkSubtle: Color(0xFF69758F),
    inkPlaceholder: Color(0xFF687691),
    inkBlack: Color(0xFF000000),
    brand: Color(0xFF162AF1),
    brandPressed: Color(0xFF1222C1),
    brandAccent: Color(0xFF4555F4),
    brandSoft: Color(0xFFE8EAFE),
    brandRing: Color(0xFFB9BFFB),
    onBrand: Color(0xFFFFFFFF),
    success: Color(0xFF117F3A),
    successStrong: Color(0xFF15803D),
    successSoft: Color(0xFFF0FDF4),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFFFBEB),
    danger: Color(0xFFD52222),
    dangerAction: Color(0xFFEF4444),
    dangerStrong: Color(0xFFB91C1C),
    dangerSoft: Color(0xFFFEF2F2),
    dangerRing: Color(0xFFFEE2E2),
    onDanger: Color(0xFFFFFFFF),
    banner: Color(0xFF141B34),
    bannerMuted: Color(0xFFD6D6D6),
    bannerBlue: Color(0xFF4A6CFF),
    bannerNavy: Color(0xFF040830),
    bannerPurple: Color(0xFF765DEF),
    bannerGreen: Color(0xFF14532D),
    scrim: Color(0x1F000000),
  );

  static const ZlPalette highContrast = ZlPalette(
    surface0: Color(0xFFFFFFFF),
    surface1: Color(0xFFFFFFFF),
    surface2: Color(0xFFF3F5F9),
    line: Color(0xFFC3CBDE),
    lineStrong: Color(0xFF7D8DB2),
    control: Color(0xFF7D8DB2),
    fill: Color(0xFFF3F5F9),
    fillPressed: Color(0xFFE9ECF3),
    ink: Color(0xFF0F1626),
    inkMuted: Color(0xFF39404D),
    inkSubtle: Color(0xFF495265),
    inkPlaceholder: Color(0xFF5D6F92),
    inkBlack: Color(0xFF000000),
    brand: Color(0xFF162AF1),
    brandPressed: Color(0xFF1222C1),
    brandAccent: Color(0xFF4555F4),
    brandSoft: Color(0xFFE8EAFE),
    brandRing: Color(0xFFB9BFFB),
    onBrand: Color(0xFFFFFFFF),
    success: Color(0xFF0E6B30),
    successStrong: Color(0xFF15803D),
    successSoft: Color(0xFFF0FDF4),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFFFBEB),
    danger: Color(0xFFB91C1C),
    dangerAction: Color(0xFFEF4444),
    dangerStrong: Color(0xFFB91C1C),
    dangerSoft: Color(0xFFFEF2F2),
    dangerRing: Color(0xFFFEE2E2),
    onDanger: Color(0xFFFFFFFF),
    banner: Color(0xFF141B34),
    bannerMuted: Color(0xFFD6D6D6),
    bannerBlue: Color(0xFF4A6CFF),
    bannerNavy: Color(0xFF040830),
    bannerPurple: Color(0xFF765DEF),
    bannerGreen: Color(0xFF14532D),
    scrim: Color(0x1F000000),
  );

  static const ZlPalette dark = light;

  final Color surface0;
  final Color surface1;
  final Color surface2;
  final Color line;
  final Color lineStrong;
  final Color control;
  final Color fill;
  final Color fillPressed;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color inkPlaceholder;
  final Color inkBlack;
  final Color brand;
  final Color brandPressed;
  final Color brandAccent;
  final Color brandSoft;
  final Color brandRing;
  final Color onBrand;
  final Color success;
  final Color successStrong;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerAction;
  final Color dangerStrong;
  final Color dangerSoft;
  final Color dangerRing;
  final Color onDanger;
  final Color banner;
  final Color bannerMuted;
  final Color bannerBlue;
  final Color bannerNavy;
  final Color bannerPurple;
  final Color bannerGreen;
  final Color scrim;

  @override
  ZlPalette copyWith() => this;

  @override
  ZlPalette lerp(ZlPalette? other, double t) => other ?? this;
}
