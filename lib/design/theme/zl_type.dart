import 'package:flutter/material.dart';

abstract final class ZlFonts {
  static const String sans = 'Cabinet Grotesk';

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];
}

@immutable
class ZlType extends ThemeExtension<ZlType> {
  const ZlType({
    required this.h1,
    required this.h2,
    required this.h3,
    required this.h4,
    required this.h5,
    required this.h6,
    required this.h6Medium,
    required this.bodyLg,
    required this.bodyLgMedium,
    required this.bodyLgBold,
    required this.body,
    required this.bodyMedium,
    required this.bodyBold,
    required this.small,
    required this.smallMedium,
    required this.smallBold,
    required this.caption,
    required this.captionBold,
  });

  factory ZlType.colored(Color ink) => ZlType(
    h1: _style(36, 44, FontWeight.w700, -0.6, ink),
    h2: _style(32, 40, FontWeight.w700, -0.4, ink),
    h3: _style(28, 36, FontWeight.w700, -0.3, ink),
    h4: _style(24, 32, FontWeight.w700, 0, ink),
    h5: _style(20, 28, FontWeight.w700, 0, ink),
    h6: _style(18, 24, FontWeight.w700, 0, ink),
    h6Medium: _style(18, 24, FontWeight.w500, 0, ink),
    bodyLg: _style(16, 24, FontWeight.w400, 0, ink),
    bodyLgMedium: _style(16, 24, FontWeight.w500, 0, ink),
    bodyLgBold: _style(16, 24, FontWeight.w700, 0, ink),
    body: _style(14, 20, FontWeight.w400, 0, ink),
    bodyMedium: _style(14, 20, FontWeight.w500, 0, ink),
    bodyBold: _style(14, 20, FontWeight.w700, 0, ink),
    small: _style(12, 18, FontWeight.w400, 0, ink),
    smallMedium: _style(12, 16, FontWeight.w500, 0, ink),
    smallBold: _style(12, 18, FontWeight.w700, 0, ink),
    caption: _style(11, 15, FontWeight.w500, 0, ink),
    captionBold: _style(11, 15, FontWeight.w700, 0, ink),
  );

  static TextStyle _style(double size, double lineHeight, FontWeight weight, double tracking, Color color) {
    return TextStyle(
      fontFamily: ZlFonts.sans,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: tracking,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle h4;
  final TextStyle h5;
  final TextStyle h6;
  final TextStyle h6Medium;
  final TextStyle bodyLg;
  final TextStyle bodyLgMedium;
  final TextStyle bodyLgBold;
  final TextStyle body;
  final TextStyle bodyMedium;
  final TextStyle bodyBold;
  final TextStyle small;
  final TextStyle smallMedium;
  final TextStyle smallBold;
  final TextStyle caption;
  final TextStyle captionBold;

  TextTheme get textTheme => TextTheme(
    displayLarge: h1,
    displayMedium: h2,
    displaySmall: h3,
    headlineMedium: h4,
    headlineSmall: h5,
    titleLarge: h6,
    titleMedium: bodyLgBold,
    titleSmall: bodyBold,
    bodyLarge: bodyLg,
    bodyMedium: body,
    bodySmall: small,
    labelLarge: bodyMedium,
    labelMedium: smallMedium,
    labelSmall: caption,
  );

  @override
  ZlType copyWith() => this;

  @override
  ZlType lerp(ZlType? other, double t) => other ?? this;
}
