import 'package:flutter/material.dart';

@immutable
class ZlShadows extends ThemeExtension<ZlShadows> {
  const ZlShadows({required this.small, required this.float});

  static const ZlShadows light = ZlShadows(
    small: [
      BoxShadow(color: Color(0x0F101828), offset: Offset(0, 1), blurRadius: 2),
      BoxShadow(color: Color(0x1A101828), offset: Offset(0, 1), blurRadius: 3),
    ],
    float: [
      BoxShadow(color: Color(0x14101828), offset: Offset(0, 4), blurRadius: 12),
      BoxShadow(color: Color(0x29101828), offset: Offset(0, 16), blurRadius: 40, spreadRadius: -8),
    ],
  );

  static const ZlShadows dark = light;

  final List<BoxShadow> small;
  final List<BoxShadow> float;

  @override
  ZlShadows copyWith({List<BoxShadow>? small, List<BoxShadow>? float}) =>
      ZlShadows(small: small ?? this.small, float: float ?? this.float);

  @override
  ZlShadows lerp(ZlShadows? other, double t) => other ?? this;
}
