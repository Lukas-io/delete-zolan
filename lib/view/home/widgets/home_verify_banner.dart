import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/view/home/widgets/home_assets.dart';

class HomeVerifyBanner extends StatelessWidget {
  const HomeVerifyBanner({super.key, required this.title, required this.body, this.onTap});

  static const double height = 89;
  static const double artSize = 68;
  static const double patternOpacity = 0.12;

  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      label: '$title. $body',
      excludeSemantics: true,
      child: ZlPressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: Container(
          height: height,
          padding: const EdgeInsets.fromLTRB(ZlSpace.s4, 0, ZlSpace.s4, 0),
          decoration: BoxDecoration(
            color: c.banner,
            borderRadius: BorderRadius.circular(ZlRadius.card),
            image: const DecorationImage(
              image: AssetImage(HomeAssets.bannerPattern),
              repeat: ImageRepeat.repeat,
              alignment: Alignment.topLeft,
              opacity: patternOpacity,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.type.h6.copyWith(color: c.onBrand)),
                    const SizedBox(height: 2),
                    Text(body, style: context.type.small.copyWith(color: c.bannerMuted)),
                  ],
                ),
              ),
              const SizedBox(width: ZlSpace.s3),
              Image.asset(HomeAssets.bannerArt, width: artSize, height: artSize, fit: BoxFit.cover),
            ],
          ),
        ),
      ),
    );
  }
}
