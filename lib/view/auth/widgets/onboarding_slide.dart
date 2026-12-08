import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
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

  static List<OnboardingSlide> _personal(BuildContext context) => [
    OnboardingSlide(
      title: context.strings.authOnboardingAsiaTitle,
      body: context.strings.authOnboardingAsiaBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthAsia,
      art: Image.asset('$_root/onboarding_asia.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: context.strings.authOnboardingGloballyTitle,
      body: context.strings.authOnboardingGloballyBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthGlobally,
      art: Image.asset('$_root/onboarding_globally.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: context.strings.authOnboardingAfricaTitle,
      body: context.strings.authOnboardingAfricaBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthAfrica,
      art: Image.asset('$_root/onboarding_africa.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: context.strings.authOnboardingStablecoinsTitle,
      body: context.strings.authOnboardingStablecoinsBody,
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
                child: const _Coin(asset: '$_root/onboarding_usdc.png'),
              ),
              Positioned(
                left: ZlOnboardingMetrics.usdtOffset.dx,
                top: ZlOnboardingMetrics.usdtOffset.dy,
                child: const _Coin(asset: '$_root/onboarding_usdt.png'),
              ),
            ],
          ),
        ),
      ),
    ),
  ];

  static List<OnboardingSlide> _business(BuildContext context) => [
    OnboardingSlide(
      title: context.strings.authOnboardingSuppliersTitle,
      body: context.strings.authOnboardingSuppliersBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthSuppliers,
      art: Image.asset('$_root/onboarding_suppliers.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: context.strings.authOnboardingRatesTitle,
      body: context.strings.authOnboardingRatesBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthWide,
      titleWidth: ZlOnboardingMetrics.titleWidthRates,
      art: Image.asset('$_root/onboarding_rates.png', fit: BoxFit.contain),
    ),
    OnboardingSlide(
      title: context.strings.authOnboardingAccountsTitle,
      body: context.strings.authOnboardingAccountsBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthWide,
      titleWidth: ZlOnboardingMetrics.titleWidthAccounts,
      art: const OnboardingAccountsArt(),
    ),
    OnboardingSlide(
      title: context.strings.authOnboardingTeamTitle,
      body: context.strings.authOnboardingTeamBody,
      bodyWidth: ZlOnboardingMetrics.bodyWidthWide,
      art: Image.asset('$_root/onboarding_team.png', fit: BoxFit.contain),
    ),
  ];

  static const int pageCount = 4;

  static int get firstPage => pageCount * 1000;

  static List<OnboardingSlide> of(BuildContext context, AccountType side) {
    final slides = side == AccountType.business ? _business(context) : _personal(context);
    assert(slides.length == pageCount);
    return slides;
  }
}

class _Coin extends StatelessWidget {
  const _Coin({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: ZlOnboardingMetrics.coinSize,
      height: ZlOnboardingMetrics.coinSize,
      fit: BoxFit.cover,
    );
  }
}
