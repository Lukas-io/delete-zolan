import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/model/common/currency.dart';

class ZlFlag extends StatelessWidget {
  const ZlFlag({super.key, required this.asset, this.size = ZlSize.flag});

  ZlFlag.currency(Currency currency, {super.key, this.size = ZlSize.flag}) : asset = currency.flagAsset;

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: context.colors.surface1, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: SvgPicture.asset(asset, width: size, height: size, fit: BoxFit.cover),
    );
  }
}
