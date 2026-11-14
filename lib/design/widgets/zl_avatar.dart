import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/model/common/currency.dart';

class ZlAvatar extends StatelessWidget {
  const ZlAvatar({super.key, this.initials, this.icon, this.image, this.size = ZlSize.leading, this.badge});

  final String? initials;
  final ZlIcons? icon;
  final ImageProvider? image;
  final double size;
  final Currency? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Widget content = image != null
        ? Image(image: image!, width: size, height: size, fit: BoxFit.cover)
        : icon != null
        ? ZlIcon(icon!, size: size * 0.45, color: c.ink)
        : Text(initials ?? '', style: context.type.h6Medium.copyWith(fontSize: size * 0.4, height: 1));
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child: content,
          ),
          if (badge != null) Positioned(right: -2, bottom: -2, child: ZlFlag.currency(badge!, size: 14)),
        ],
      ),
    );
  }
}
