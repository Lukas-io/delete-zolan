import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

enum ZlHairlineSide { top, bottom, none }

class ZlFrostedSurface extends StatelessWidget {
  const ZlFrostedSurface({
    super.key,
    required this.child,
    this.tint,
    this.reveal,
    this.hairline = ZlHairlineSide.top,
    this.padding = EdgeInsets.zero,
  });

  static const double blur = 24;
  static const double opacity = 0.82;
  static const double opacityHighContrast = 1;

  static const ImageFilterConfig _filter = ImageFilterConfig.blur(sigmaX: blur, sigmaY: blur, bounded: true);

  final Widget child;
  final Color? tint;
  final ValueListenable<double>? reveal;
  final ZlHairlineSide hairline;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final reveal = this.reveal;
    return reveal == null ? _always(context) : _revealed(context, reveal);
  }

  Widget _always(BuildContext context) {
    final c = context.colors;
    final alpha = MediaQuery.highContrastOf(context) ? opacityHighContrast : opacity;
    final line = BorderSide(color: c.line, width: ZlSize.hairline);
    return ClipRect(
      child: BackdropFilter(
        filterConfig: _filter,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: (tint ?? c.surface1).withValues(alpha: alpha),
            border: switch (hairline) {
              ZlHairlineSide.top => Border(top: line),
              ZlHairlineSide.bottom => Border(bottom: line),
              ZlHairlineSide.none => null,
            },
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _revealed(BuildContext context, ValueListenable<double> reveal) {
    final c = context.colors;
    final alpha = MediaQuery.highContrastOf(context) ? opacityHighContrast : opacity;
    final tintColor = (tint ?? c.surface1).withValues(alpha: alpha);
    final isInstant = context.reducesMotion;
    return ClipRect(
      child: ValueListenableBuilder<double>(
        valueListenable: reveal,
        child: Padding(padding: padding, child: child),
        builder: (context, raw, content) {
          final value = isInstant ? (raw > 0 ? 1.0 : 0.0) : raw;
          return BackdropFilter(
            enabled: value > 0,
            filterConfig: _filter,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: value,
                    child: ColoredBox(color: tintColor),
                  ),
                ),
                if (hairline != ZlHairlineSide.none)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: hairline == ZlHairlineSide.top ? 0 : null,
                    bottom: hairline == ZlHairlineSide.bottom ? 0 : null,
                    height: ZlSize.hairline,
                    child: Opacity(
                      opacity: value,
                      child: ColoredBox(color: c.line),
                    ),
                  ),
                content!,
              ],
            ),
          );
        },
      ),
    );
  }
}
