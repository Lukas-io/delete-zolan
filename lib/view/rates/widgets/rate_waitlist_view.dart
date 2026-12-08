import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_balanced_text.dart';
import 'package:zolan/model/rates/rate_currency.dart';
import 'package:zolan/view/rates/widgets/rates_assets.dart';

class RateWaitlistView extends StatelessWidget {
  const RateWaitlistView({super.key, required this.currency});

  final RateCurrency currency;

  static const double _imageSize = 120;
  static const double _bodyWidth = 277;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // TODO(design) N11: the copy asks what the user would send, but no input is drawn
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(RatesAssets.waitlist, width: _imageSize, height: _imageSize),
          const SizedBox(height: ZlSpace.s4),
          ZlBalancedText(context.strings.ratesWaitlistTitle(currency.country), style: context.type.h5),
          const SizedBox(height: ZlSpace.s1),
          SizedBox(
            width: _bodyWidth,
            child: ZlBalancedText(
              context.strings.ratesWaitlistBody(currency.code),
              style: context.type.bodyMedium.copyWith(color: c.inkSubtle),
            ),
          ),
        ],
      ),
    );
  }
}
