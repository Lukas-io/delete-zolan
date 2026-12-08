import 'package:flutter/material.dart';
import 'package:zolan/controller/auth/onboarding_controller.dart';
import 'package:zolan/core/copy/auth_copy.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/view/auth/widgets/onboarding_accounts_art.dart';

class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.body,
    required this.bodyWidth,
    required this.art,
    this.titleWidth,
  });

  final String title;
  final String body;
  final double bodyWidth;
  final double? titleWidth;
  final Widget art;
}

abstract final class OnboardingSlides {
  static const String _root = 'assets/images/onboarding';

  static final List<OnboardingSlide> personal = [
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

  static final List<OnboardingSlide> business = [
    OnboardingSlide(
      title: AuthOnboardingCopy.suppliersTitle,
      body: AuthOnboardingCopy.suppliersBody,
      bodyWidth: 285,
      art: Image.asset('$_root/onboarding_suppliers.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.ratesTitle,
      body: AuthOnboardingCopy.ratesBody,
      bodyWidth: 343,
      titleWidth: 219,
      art: Image.asset('$_root/onboarding_rates.png', fit: BoxFit.contain),
    ),
    const OnboardingSlide(
      title: AuthOnboardingCopy.accountsTitle,
      body: AuthOnboardingCopy.accountsBody,
      bodyWidth: 343,
      titleWidth: 249,
      art: OnboardingAccountsArt(),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.teamTitle,
      body: AuthOnboardingCopy.teamBody,
      bodyWidth: 343,
      art: Image.asset('$_root/onboarding_team.png', fit: BoxFit.contain),
    ),
  ];

  static List<OnboardingSlide> of(AccountType side) {
    final slides = side == AccountType.business ? business : personal;
    assert(slides.length == OnboardingController.pageCount);
    return slides;
  }

  static const Size artBox = Size(330, 310);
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
