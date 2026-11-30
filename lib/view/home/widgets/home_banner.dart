import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_page_dots.dart';
import 'package:zolan/view/home/widgets/home_assets.dart';

enum HomeBannerKind { africa, usdChina, india, stablecoin }

class HomeBanners extends StatefulWidget {
  const HomeBanners({super.key, this.kinds = HomeBannerKind.values});

  final List<HomeBannerKind> kinds;

  @override
  State<HomeBanners> createState() => _HomeBannersState();
}

class _HomeBannersState extends State<HomeBanners> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: HomeBanner.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.kinds.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => HomeBanner(kind: widget.kinds[index]),
          ),
        ),
        const SizedBox(height: ZlSpace.s2),
        ZlPageDots(count: widget.kinds.length, index: _index),
      ],
    );
  }
}

class HomeBanner extends StatelessWidget {
  const HomeBanner({super.key, required this.kind});

  static const double height = 110;

  final HomeBannerKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final background = switch (kind) {
      HomeBannerKind.africa => c.bannerBlue,
      HomeBannerKind.usdChina => c.bannerNavy,
      HomeBannerKind.india => c.bannerPurple,
      HomeBannerKind.stablecoin => c.bannerGreen,
    };
    final (text, style, textWidth) = switch (kind) {
      HomeBannerKind.africa => (HomeCopy.bannerAfrica, context.type.bodyLgBold, 156.0),
      HomeBannerKind.usdChina => (HomeCopy.bannerUsdChina, context.type.bodyLgBold, 156.0),
      HomeBannerKind.india => (HomeCopy.bannerIndia, context.type.h5, 155.0),
      HomeBannerKind.stablecoin => (HomeCopy.bannerStablecoin, context.type.h6, 165.0),
    };
    final textBlock = Padding(
      padding: const EdgeInsets.all(ZlSpace.s4),
      child: SizedBox(
        width: textWidth,
        child: Text(text, style: style.copyWith(color: c.onBrand)),
      ),
    );
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(ZlRadius.card)),
      child: Row(
        children: [
          if (kind == HomeBannerKind.stablecoin) textBlock else Expanded(child: textBlock),
          Expanded(child: _BannerArt(kind: kind)),
        ],
      ),
    );
  }
}

class _BannerArt extends StatelessWidget {
  const _BannerArt({required this.kind});

  final HomeBannerKind kind;

  static const double _africaTilt = -32.86 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    return switch (kind) {
      HomeBannerKind.africa => Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: -46.5,
            top: -127,
            width: 296.173,
            height: 289.154,
            child: Center(
              child: Transform.rotate(
                angle: _africaTilt,
                child: Image.asset(HomeAssets.bannerAfrica, width: 223.478, height: 199.883, fit: BoxFit.cover),
              ),
            ),
          ),
        ],
      ),
      HomeBannerKind.usdChina => _placed(HomeAssets.bannerUsdChina, left: 17.5, top: -19, size: 138),
      HomeBannerKind.india => _placed(HomeAssets.bannerIndia, left: 39.5, top: 4, size: 102),
      HomeBannerKind.stablecoin => Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(left: 65, top: 13, width: 56, height: 56, child: Image.asset(HomeAssets.bannerUsdc)),
          Positioned(left: 35, top: 41, width: 56, height: 56, child: Image.asset(HomeAssets.bannerUsdt)),
        ],
      ),
    };
  }

  Widget _placed(String asset, {required double left, required double top, required double size}) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [Positioned(left: left, top: top, width: size, height: size, child: Image.asset(asset))],
    );
  }
}
