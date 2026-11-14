import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';

abstract final class ZlGlow {
  static const double topOpacity = 0.755;
  static const double fadeBelowBar = 118;

  static LinearGradient brand(BuildContext context) {
    final brand = context.colors.brand;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [brand.withValues(alpha: topOpacity), brand.withValues(alpha: 0)],
    );
  }
}
