import 'package:flutter/material.dart';
import 'package:zolan/core/copy/rates_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/model/rates/rate_currency.dart';

class RateSections extends StatelessWidget {
  const RateSections({super.key, required this.sections, required this.onTap});

  final Map<RateRegion, List<RateCurrency>> sections;
  final ValueChanged<RateCurrency> onTap;

  static String titleOf(RateRegion region) => switch (region) {
    RateRegion.global => RatesCopy.global,
    RateRegion.africa => RatesCopy.africa,
    RateRegion.asia => RatesCopy.asia,
  };

  @override
  Widget build(BuildContext context) {
    final entries = sections.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(height: ZlSpace.s4),
          Semantics(
            header: true,
            child: Text(
              titleOf(entries[i].key),
              style: context.type.bodyMedium.copyWith(color: context.colors.inkSubtle),
            ),
          ),
          const SizedBox(height: ZlSpace.s2),
          for (final currency in entries[i].value)
            ZlListRow(
              title: currency.country,
              subtitle: currency.name,
              leading: ZlFlag(asset: currency.flagAsset, size: ZlSize.leading),
              showsChevron: false,
              onTap: () => onTap(currency),
            ),
        ],
      ],
    );
  }
}
