import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlPageDots extends StatelessWidget {
  const ZlPageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 8,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
              child: SizedBox.square(
                dimension: 8,
                child: Center(
                  child: AnimatedContainer(
                    duration: ZlMotion.of(context, ZlMotion.standard),
                    curve: ZlMotion.springSnappy,
                    width: i == index ? 8 : 6,
                    height: i == index ? 8 : 6,
                    decoration: BoxDecoration(color: i == index ? c.brand : c.lineStrong, shape: BoxShape.circle),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
