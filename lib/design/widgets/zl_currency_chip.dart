import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/common/currency.dart';

class ZlCurrencyChip extends StatelessWidget {
  const ZlCurrencyChip({super.key, required this.code, required this.flagAsset, this.onTap});

  ZlCurrencyChip.currency(Currency currency, {super.key, this.onTap})
    : code = currency.code,
      flagAsset = currency.flagAsset;

  final String code;
  final String flagAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      label: code,
      excludeSemantics: true,
      child: ZlPressable(
        onTap: onTap,
        child: Container(
          height: ZlSize.chip,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
          decoration: ShapeDecoration(
            shape: StadiumBorder(side: BorderSide(color: c.line)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZlFlag(asset: flagAsset),
              const SizedBox(width: ZlSpace.s1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s1),
                child: Text(code, style: context.type.bodyMedium),
              ),
              if (onTap != null) ZlIcon(ZlIcons.chevronDown, size: ZlSize.iconField, color: c.inkSubtle),
            ],
          ),
        ),
      ),
    );
  }
}
