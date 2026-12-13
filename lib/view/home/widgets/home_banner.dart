import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/core/services/zl_auto_advance.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_page_dots.dart';
import 'package:zolan/view/home/widgets/home_assets.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

// TODO(api): GAPS S110, the banners are hardcoded
enum HomeBannerKind { africa, usdChina, india, stablecoin }

class HomeBanners extends StatefulWidget {
  const HomeBanners({super.key, this.kinds = HomeBannerKind.values});

  final List<HomeBannerKind> kinds;

  @override
  State<HomeBanners> createState() => _HomeBannersState();
}

class _HomeBannersState extends State<HomeBanners> {
  final PageController _controller = PageController();
  final ZlAutoAdvance _autoAdvance = ZlAutoAdvance(interval: ZlRemoteConfig.to.timings.bannerAutoplay);
  late final Worker _advanceWorker;
  Duration _pageDuration = Duration.zero;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _advanceWorker = ever<int>(_autoAdvance.ticks, (_) => _advance());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pageDuration = ZlMotion.of(context, ZlMotion.pageTurn);
    if (context.reducesMotion) {
      _autoAdvance.stop();
    } else {
      _autoAdvance.start(_pageDuration);
    }
  }

  @override
  void dispose() {
    _advanceWorker.dispose();
    _autoAdvance.stop();
    _controller.dispose();
    super.dispose();
  }

  void _advance() {
    if (!_controller.hasClients) return;
    _controller.animateToPage(
      (_index + 1) % widget.kinds.length,
      duration: _pageDuration,
      curve: ZlMotion.pageTurnCurve,
    );
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
    _autoAdvance.reschedule();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Listener(
          onPointerDown: (_) => _autoAdvance.hold(),
          onPointerUp: (_) => _autoAdvance.release(),
          onPointerCancel: (_) => _autoAdvance.release(),
          child: SizedBox(
            height: ZlBannerMetrics.height,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.kinds.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) => HomeBanner(kind: widget.kinds[index]),
            ),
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
      HomeBannerKind.africa => (
        context.strings.homeBannerAfrica,
        context.type.bodyLgBold,
        ZlBannerMetrics.africaTextWidth,
      ),
      HomeBannerKind.usdChina => (
        context.strings.homeBannerUsdChina,
        context.type.bodyLgBold,
        ZlBannerMetrics.usdChinaTextWidth,
      ),
      HomeBannerKind.india => (context.strings.homeBannerIndia, context.type.h5, ZlBannerMetrics.indiaTextWidth),
      HomeBannerKind.stablecoin => (
        context.strings.homeBannerStablecoin,
        context.type.h6,
        ZlBannerMetrics.stablecoinTextWidth,
      ),
    };
    final textBlock = Padding(
      padding: const EdgeInsets.all(ZlSpace.s4),
      child: SizedBox(
        width: textWidth,
        child: Text(text, style: style.copyWith(color: c.onBrand)),
      ),
    );
    return Container(
      height: ZlBannerMetrics.height,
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

  static const double _africaTilt = ZlBannerMetrics.africaTiltDegrees * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    return switch (kind) {
      HomeBannerKind.africa => Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: ZlBannerMetrics.africaFrame.left,
            top: ZlBannerMetrics.africaFrame.top,
            width: ZlBannerMetrics.africaFrame.width,
            height: ZlBannerMetrics.africaFrame.height,
            child: Center(
              child: Transform.rotate(
                angle: _africaTilt,
                child: Image.asset(
                  HomeAssets.bannerAfrica,
                  width: ZlBannerMetrics.africaImage.width,
                  height: ZlBannerMetrics.africaImage.height,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
      HomeBannerKind.usdChina => _placed(
        HomeAssets.bannerUsdChina,
        offset: ZlBannerMetrics.usdChinaOffset,
        size: ZlBannerMetrics.usdChinaSize,
      ),
      HomeBannerKind.india => _placed(
        HomeAssets.bannerIndia,
        offset: ZlBannerMetrics.indiaOffset,
        size: ZlBannerMetrics.indiaSize,
      ),
      HomeBannerKind.stablecoin => Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          _coin(HomeAssets.bannerUsdc, ZlBannerMetrics.usdcOffset),
          _coin(HomeAssets.bannerUsdt, ZlBannerMetrics.usdtOffset),
        ],
      ),
    };
  }

  Widget _coin(String asset, Offset offset) {
    return Positioned(
      left: offset.dx,
      top: offset.dy,
      width: ZlBannerMetrics.coinSize,
      height: ZlBannerMetrics.coinSize,
      child: Image.asset(asset),
    );
  }

  Widget _placed(String asset, {required Offset offset, required double size}) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [Positioned(left: offset.dx, top: offset.dy, width: size, height: size, child: Image.asset(asset))],
    );
  }
}
