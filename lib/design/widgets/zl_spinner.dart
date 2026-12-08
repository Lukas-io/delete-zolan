import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class ZlSpinner extends StatelessWidget {
  const ZlSpinner({super.key, required this.color, this.size = 16, this.strokeWidth = 2});

  final Color color;
  final double size;
  final double strokeWidth;

  static const double _cupertinoDiameter = 20;

  bool _isCupertino(BuildContext context) => switch (Theme.of(context).platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final isCupertino = _isCupertino(context);
    final indicator = CircularProgressIndicator.adaptive(
      strokeWidth: strokeWidth,
      strokeCap: StrokeCap.round,
      valueColor: isCupertino ? null : AlwaysStoppedAnimation(color),
      backgroundColor: isCupertino ? color : null,
    );
    return Semantics(
      label: context.strings.commonLoading,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: isCupertino
              ? FittedBox(
                  child: SizedBox.square(dimension: _cupertinoDiameter, child: indicator),
                )
              : indicator,
        ),
      ),
    );
  }
}
