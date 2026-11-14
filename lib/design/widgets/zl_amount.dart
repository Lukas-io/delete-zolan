import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/model/common/money.dart';

class ZlAmount extends StatelessWidget {
  const ZlAmount({super.key, required this.money, this.style, this.isHidden = false, this.color, this.signed});

  final Money money;
  final TextStyle? style;
  final bool isHidden;
  final Color? color;
  final bool? signed;

  static const String hiddenMask = '••••••';

  @override
  Widget build(BuildContext context) {
    final base = (style ?? context.type.h2).copyWith(color: color);
    final text = isHidden ? hiddenMask : money.formatted;
    return ZlRoll(text: text, style: base);
  }
}
