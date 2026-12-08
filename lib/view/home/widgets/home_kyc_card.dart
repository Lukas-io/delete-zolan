import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/view/home/widgets/home_assets.dart';

class HomeKycCard extends StatelessWidget {
  const HomeKycCard({super.key, required this.kyc, required this.isBusiness, required this.onVerify});

  static const double height = 120;
  static const double textWidth = 165;
  static const double artSize = 120;

  final KycState kyc;
  final bool isBusiness;
  final VoidCallback onVerify;

  (String, String, String?) _copy(BuildContext context) {
    if (kyc.isInReview) return (context.strings.kycCardPendingTitle, context.strings.kycReviewBody, null);
    // TODO(design): N19 the in review and failed cards are not drawn
    if (kyc.hasFailed) {
      return (context.strings.kycCardFailedTitle, context.strings.kycCardFailedBody, context.strings.kycTryAgain);
    }
    return (
      isBusiness ? context.strings.kycCardTitleBusiness : context.strings.kycCardTitle,
      context.strings.kycCardBody,
      context.strings.kycCardAction,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (title, body, action) = _copy(context);
    final onTap = action == null ? null : onVerify;
    return Semantics(
      button: onTap != null,
      label: '$title. $body',
      excludeSemantics: true,
      child: ZlPressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: c.brand, borderRadius: BorderRadius.circular(ZlRadius.card)),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                child: Image.asset(HomeAssets.verifyAccount, width: artSize, height: artSize, fit: BoxFit.contain),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s4, vertical: ZlSpace.s3h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: textWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: context.type.bodyLgBold.copyWith(color: c.onBrand)),
                          const SizedBox(height: 2),
                          Text(body, style: context.type.smallMedium.copyWith(color: c.lineStrong)),
                        ],
                      ),
                    ),
                    if (action != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: ZlSpace.s1),
                        decoration: ShapeDecoration(color: c.onBrand, shape: const StadiumBorder()),
                        child: Text(action, style: context.type.smallMedium.copyWith(color: c.brand)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
