import 'package:flutter/material.dart';
import 'package:zolan/core/copy/auth_copy.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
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
      bodyWidth: ZlOnboardingMetrics.bodyWidthAsia,
      art: Image.asset('$_root/onboarding_asia.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.globallyTitle,
      body: AuthOnboardingCopy.globallyBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthGlobally,
      art: Image.asset('$_root/onboarding_globally.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.africaTitle,
      body: AuthOnboardingCopy.africaBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthAfrica,
      art: Image.asset('$_root/onboarding_africa.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.stablecoinsTitle,
      body: AuthOnboardingCopy.stablecoinsBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthStablecoins,
      art: FittedBox(
        child: SizedBox(
          width: ZlOnboardingMetrics.stablecoinArt.width,
          height: ZlOnboardingMetrics.stablecoinArt.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: ZlOnboardingMetrics.usdcOffset.dx,
                top: ZlOnboardingMetrics.usdcOffset.dy,
                child: _Coin(asset: '$_root/onboarding_usdc.png'),
              ),
              Positioned(
                left: ZlOnboardingMetrics.usdtOffset.dx,
                top: ZlOnboardingMetrics.usdtOffset.dy,
                child: _Coin(asset: '$_root/onboarding_usdt.png'),
              ),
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
      bodyWidth: ZlOnboardingMetrics.bodyWidthSuppliers,
      art: Image.asset('$_root/onboarding_suppliers.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.ratesTitle,
      body: AuthOnboardingCopy.ratesBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthWide,
      titleWidth: ZlOnboardingMetrics.titleWidthRates,
      art: Image.asset('$_root/onboarding_rates.png', fit: BoxFit.contain),
    ),
    const OnboardingSlide(
      title: AuthOnboardingCopy.accountsTitle,
      body: AuthOnboardingCopy.accountsBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthWide,
      titleWidth: ZlOnboardingMetrics.titleWidthAccounts,
      art: OnboardingAccountsArt(),
    ),
    OnboardingSlide(
      title: AuthOnboardingCopy.teamTitle,
      body: AuthOnboardingCopy.teamBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthWide,
      art: Image.asset('$_root/onboarding_team.png', fit: BoxFit.contain),
    ),
  ];

  static int get pageCount => personal.length;

  static int get firstPage => pageCount * 1000;

  static List<OnboardingSlide> of(AccountType side) {
    assert(personal.length == business.length);
    return side == AccountType.business ? business : personal;
  }
}

class _Coin extends StatelessWidget {
  const _Coin({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(asset, width: ZlOnboardingMetrics.coinSize, height: ZlOnboardingMetrics.coinSize, fit: BoxFit.cover);
  }
}
