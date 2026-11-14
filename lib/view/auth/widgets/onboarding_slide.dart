import 'package:flutter/material.dart';
import 'package:zolan/controller/auth/onboarding_controller.dart';
import 'package:zolan/core/copy/auth_copy.dart';

class OnboardingSlide {
  const OnboardingSlide({required this.title, required this.body, required this.bodyWidth, required this.art});

  final String title;
  final String body;
  final double bodyWidth;
  final Widget art;
}

abstract final class OnboardingSlides {
  static const String _root = 'assets/images/onboarding';

  static final List<OnboardingSlide> all = [
    OnboardingSlide(
      title: AuthOnboardingCopy.asiaTitle,
      body: AuthOnboardingCopy.asiaBody,
      bodyWidth: 285,
      art: Image.asset('$_root/onboarding_asia.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.globallyTitle,
      body: AuthOnboardingCopy.globallyBody,
      bodyWidth: 219,
      art: Image.asset('$_root/onboarding_globally.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.africaTitle,
      body: AuthOnboardingCopy.africaBody,
      bodyWidth: 260,
      art: Image.asset('$_root/onboarding_africa.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.stablecoinsTitle,
      body: AuthOnboardingCopy.stablecoinsBody,
      bodyWidth: 277,
      art: const FittedBox(
        child: SizedBox(
          width: 282,
          height: 258,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: 98, top: -6, child: _Coin(asset: '$_root/onboarding_usdc.png')),
              Positioned(left: -6, top: 74, child: _Coin(asset: '$_root/onboarding_usdt.png')),
            ],
          ),
        ),
      ),
    ),
  ];

  static const Size artBox = Size(330, 310);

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
