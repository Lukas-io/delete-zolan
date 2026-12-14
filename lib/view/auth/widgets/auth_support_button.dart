import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/services/zl_support.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class AuthSupportButton extends StatelessWidget {
  const AuthSupportButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.strings.homeSupport,
      excludeSemantics: true,
      child: ZlPressable.text(
        onTap: ZlSupport.open,
        child: SizedBox.square(
          dimension: ZlSize.leading,
          child: Align(
            alignment: Alignment.centerRight,
            child: ZlIcon(ZlIcons.chat, size: ZlSize.iconBar, color: context.colors.ink),
          ),
        ),
      ),
    );
  }
}
