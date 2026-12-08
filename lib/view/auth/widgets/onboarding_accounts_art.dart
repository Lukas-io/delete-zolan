import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';

class OnboardingAccountsArt extends StatelessWidget {
  const OnboardingAccountsArt({super.key});

  static const double _cardWidth = 243;
  static const double _cardHeight = 112;
  static const double _step = 68;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: _cardWidth + 28,
        height: _cardHeight + _step * 2,
        child: Stack(
          children: [
            Positioned(
              left: 14,
              top: 0,
              child: _AccountCard(
                flag: 'assets/flags/gbp.svg',
                code: context.strings.authOnboardingGbpCode,
                amount: context.strings.authOnboardingGbpAmount,
                width: _cardWidth - 14,
              ),
            ),
            Positioned(
              left: 7,
              top: _step,
              child: _AccountCard(
                flag: 'assets/flags/eur.svg',
                code: context.strings.authOnboardingEurCode,
                amount: context.strings.authOnboardingEurAmount,
                width: _cardWidth - 7,
              ),
            ),
            Positioned(
              left: 0,
              top: _step * 2,
              child: _AccountCard(
                flag: 'assets/flags/usd.svg',
                code: context.strings.authOnboardingUsdCode,
                amount: context.strings.authOnboardingUsdAmount,
                width: _cardWidth,
                accountMask: context.strings.authOnboardingUsdAccountMask,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.flag,
    required this.code,
    required this.amount,
    required this.width,
    this.accountMask,
  });

  final String flag;
  final String code;
  final String amount;
  final double width;
  final String? accountMask;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: width,
      height: OnboardingAccountsArt._cardHeight,
      padding: const EdgeInsets.all(ZlSpace.s3),
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(ZlRadius.md),
        border: Border.all(color: c.line, width: ZlSize.hairline),
        boxShadow: [BoxShadow(color: c.ink.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ZlFlag(asset: flag, size: 20),
              const SizedBox(width: ZlSpace.s2),
              Text(code, style: context.type.small),
            ],
          ),
          const SizedBox(height: ZlSpace.s3),
          Text(amount, style: context.type.bodyBold),
          if (accountMask != null) ...[
            const SizedBox(height: ZlSpace.s1),
            Row(
              children: [
                ZlIcon(ZlIcons.bank, size: 14, color: c.inkSubtle),
                const SizedBox(width: ZlSpace.s2),
                Text(accountMask!, style: context.type.small.copyWith(color: c.inkSubtle)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
