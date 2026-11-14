import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/theme/zl_palette.dart';
import 'package:zolan/design/theme/zl_shadows.dart';
import 'package:zolan/design/theme/zl_type.dart';

abstract final class ZlTheme {
  static final ThemeData dark = _build(Brightness.dark, ZlPalette.dark, ZlShadows.dark);
  static final ThemeData light = _build(Brightness.light, ZlPalette.light, ZlShadows.light);
  static final ThemeData highContrast = _build(Brightness.light, ZlPalette.highContrast, ZlShadows.light);

  static ThemeData _build(Brightness brightness, ZlPalette c, ZlShadows shadows) {
    final type = ZlType.colored(c.ink);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: ZlFonts.sans,
      scaffoldBackgroundColor: c.surface0,
      canvasColor: c.surface0,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: type.textTheme,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: c.brand,
        onPrimary: c.onBrand,
        secondary: c.brandAccent,
        onSecondary: c.onBrand,
        error: c.danger,
        onError: c.onDanger,
        surface: c.surface0,
        onSurface: c.ink,
        surfaceContainerLowest: c.surface0,
        surfaceContainerLow: c.surface1,
        surfaceContainer: c.surface1,
        surfaceContainerHigh: c.surface2,
        surfaceContainerHighest: c.fill,
        outline: c.lineStrong,
        outlineVariant: c.line,
        scrim: c.scrim,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.brand,
        selectionColor: c.brandSoft,
        selectionHandleColor: c.brand,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: type.h6,
        systemOverlayStyle: systemUi(Brightness.light),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent, elevation: 0),
      dividerTheme: DividerThemeData(color: c.line, thickness: ZlSize.hairline, space: 1),
      extensions: [c, shadows, type],
    );
  }

  static SystemUiOverlayStyle systemUi(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: brightness,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    );
  }
}
