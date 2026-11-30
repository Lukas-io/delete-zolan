import 'package:flutter/material.dart';
import 'package:zolan/core/copy/rates_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/wallet/rate.dart';

class RateRow extends StatelessWidget {
  const RateRow({super.key, required this.rate, this.onTap});

  static const double _overlap = 4;
  static const double _rowHeight = 48;

  final ExchangeRate rate;
  final VoidCallback? onTap;

  String get _title => '${rate.from.code} ${RatesCopy.to} ${rate.to.code}';

  String get _value => '${rate.from.symbol}1 = ${rate.to.symbol}${ZlFormat.rate(rate.rate)}';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = SizedBox(
      height: _rowHeight,
      child: Row(
        children: [
          SizedBox(
            width: ZlSize.flagRow * 2 - _overlap,
            height: ZlSize.flagRow,
            child: Stack(
              children: [
                Positioned(
                  left: ZlSize.flagRow - _overlap,
                  child: ZlFlag.currency(rate.to, size: ZlSize.flagRow),
                ),
                Positioned(left: 0, child: ZlFlag.currency(rate.from, size: ZlSize.flagRow)),
              ],
            ),
          ),
          const SizedBox(width: ZlSpace.s3),
          Expanded(
            child: Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyLgMedium),
          ),
          const SizedBox(width: ZlSpace.s3),
          Text(_value, maxLines: 1, style: context.type.bodyLg.copyWith(color: c.inkMuted)),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      excludeSemantics: onTap != null,
      label: '$_title, $_value',
      child: onTap == null ? row : ZlPressable.row(onTap: onTap, child: row),
    );
  }
}
