import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlSegmented extends StatelessWidget {
  const ZlSegmented({super.key, required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: ZlSize.button,
      padding: const EdgeInsets.all(ZlSpace.s1),
      decoration: ShapeDecoration(color: c.fill, shape: const StadiumBorder()),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / labels.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: ZlMotion.of(context, ZlMotion.elastic),
                curve: ZlMotion.springSnappy,
                left: width * index,
                width: width,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: ShapeDecoration(color: c.surface1, shape: const StadiumBorder()),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == index,
                        excludeSemantics: true,
                        label: labels[i],
                        child: ZlPressable.text(
                          onTap: () {
                            if (i == index) return;
                            ZlHaptics.selectionChanged();
                            onChanged(i);
                          },
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: ZlMotion.of(context, ZlMotion.quick),
                              style: (i == index ? context.type.bodyBold : context.type.bodyMedium).copyWith(
                                color: i == index ? c.ink : c.inkSubtle,
                              ),
                              child: Text(labels[i]),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
