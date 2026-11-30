import 'dart:io';

import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/view/account/widgets/account_svg_icon.dart';

class AccountAvatar extends StatelessWidget {
  const AccountAvatar({super.key, required this.profile, this.onEdit, this.semanticLabel});

  final UserProfile? profile;
  final VoidCallback? onEdit;
  final String? semanticLabel;

  static const double size = 80;
  static const double badgeSize = 28;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final path = profile?.photoPath;
    final Widget avatar = path == null
        ? const AccountSvgIcon(AccountAsset.avatar, size: size)
        : ZlAvatar(image: FileImage(File(path)), size: size);
    if (onEdit == null) return avatar;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: ZlPressable.text(
        onTap: onEdit,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: BoxDecoration(
                    color: c.surface1,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.line),
                  ),
                  alignment: Alignment.center,
                  child: ZlIcon(ZlIcons.edit, size: 16, color: c.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
