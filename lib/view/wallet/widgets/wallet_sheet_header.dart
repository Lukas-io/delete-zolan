import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class WalletSheetHeader extends StatelessWidget {
  const WalletSheetHeader({super.key, required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ZlSize.topBar,
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: context.type.h6)),
          ),
          Semantics(
            button: true,
            label: context.strings.commonClose,
            excludeSemantics: true,
            child: ZlPressable.text(
              onTap: onClose,
              child: SizedBox.square(
                dimension: 32,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZlIcon(ZlIcons.close, size: ZlSize.iconField, color: context.colors.ink),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
