import 'package:flutter/material.dart';
import 'package:zolan/controller/auth/onboarding_controller.dart';
import 'package:zolan/core/copy/auth_copy.dart';

class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.body,
    required this.bodyWidth,
    required this.artSize,
    required this.art,
  });

  final String title;
  final String body;
  final double bodyWidth;
  final Size artSize;
  final Widget art;
}

abstract final class OnboardingSlides {
  static const String _root = 'assets/images/onboarding';

  static final List<OnboardingSlide> all = [
    OnboardingSlide(
      title: AuthOnboardingCopy.asiaTitle,
      body: AuthOnboardingCopy.asiaBody,
      bodyWidth: 285,
      artSize: const Size(343, 343),
      art: Image.asset('$_root/onboarding_asia.png', width: 343, height: 343, fit: BoxFit.cover),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.globallyTitle,
      body: AuthOnboardingCopy.globallyBody,
      bodyWidth: 219,
      artSize: const Size(291, 388),
      art: Image.asset('$_root/onboarding_globally.png', width: 291, height: 388, fit: BoxFit.cover),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.africaTitle,
      body: AuthOnboardingCopy.africaBody,
      bodyWidth: 260,
      artSize: const Size(400, 358),
      art: Image.asset('$_root/onboarding_africa.png', width: 400, height: 358, fit: BoxFit.cover),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.stablecoinsTitle,
      body: AuthOnboardingCopy.stablecoinsBody,
      bodyWidth: 277,
      artSize: const Size(400, 358),
      art: const SizedBox(
        width: 400,
        height: 358,
        child: Stack(
          children: [
            Positioned(
              left: 157.5,
              top: 44,
              child: _Coin(asset: '$_root/onboarding_usdc.png'),
            ),
            Positioned(
              left: 53.5,
              top: 124,
              child: _Coin(asset: '$_root/onboarding_usdt.png'),
            ),
          ],
        ),
      ),
    ),
  ];

  static int get count {
    assert(all.length == OnboardingController.pageCount);
    return all.length;
  }
}

class _Coin extends StatelessWidget {
  const _Coin({required this.asset});

  static const double size = 190;

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(asset, width: size, height: size, fit: BoxFit.cover);
  }
}
