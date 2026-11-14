import 'dart:math' as math;

import 'package:flutter/widgets.dart';

abstract final class ZlTextScale {
  static const double max = 1.6;
  static const double chrome = 1.2;
  static const double bodySize = 16;
  static const double displaySize = 32;
  static const double displayMax = 1.2;

  static Widget chromeCapped(Widget child) => Builder(
    builder: (context) => MediaQuery.withClampedTextScaling(maxScaleFactor: chrome, child: child),
  );

  static Widget wrap(Widget child) => Builder(
    builder: (context) {
      final data = MediaQuery.of(context);
      return MediaQuery(
        data: data.copyWith(textScaler: ZlTextScaler(data.textScaler)),
        child: child,
      );
    },
  );
}

@immutable
class ZlTextScaler extends TextScaler {
  const ZlTextScaler(this.base);

  final TextScaler base;

  @override
  double scale(double fontSize) {
    if (fontSize <= 0) return fontSize;
    final progress = ((fontSize - ZlTextScale.bodySize) / (ZlTextScale.displaySize - ZlTextScale.bodySize)).clamp(
      0.0,
      1.0,
    );
    final cap = ZlTextScale.max + (ZlTextScale.displayMax - ZlTextScale.max) * progress;
    return math.min(base.scale(fontSize), fontSize * cap);
  }

  @override
  double get textScaleFactor => scale(ZlTextScale.bodySize) / ZlTextScale.bodySize;

  @override
  bool operator ==(Object other) => other is ZlTextScaler && other.base == base;

  @override
  int get hashCode => base.hashCode;
}
