import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlGlassFill extends StatelessWidget {
  const ZlGlassFill({super.key, required this.radius, required this.child, this.color, this.padding, this.constraints});

  static const double blur = 30;
  static const double tint = 0.06;

  static const ImageFilterConfig _config = ImageFilterConfig.blur(sigmaX: blur, sigmaY: blur, bounded: true);

  final BorderRadius radius;
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filterConfig: _config,
        child: Container(
          constraints: constraints,
          padding: padding,
          color: color ?? context.colors.ink.withValues(alpha: tint),
          child: child,
        ),
      ),
    );
  }
}
