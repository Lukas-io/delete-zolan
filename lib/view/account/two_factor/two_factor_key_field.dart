import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/account/two_factor_controller.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

class TwoFactorKeyField extends StatelessWidget {
  const TwoFactorKeyField({super.key, required this.secret, required this.controller});

  final String secret;
  final TwoFactorController controller;

  Future<void> _copy() async {
    if (!await controller.key.copy(secret)) {
      ZlToast.error(ZlL10n.strings.twoFactorCopyFailed);
      return;
    }
    ZlHaptics.success();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlFieldFrame(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: SelectableText(secret, maxLines: 1, style: context.type.body.copyWith(color: c.ink)),
            ),
          ),
          const SizedBox(width: 12),
          Obx(
            () => ZlPressable(
              onTap: _copy,
              semanticLabel: context.strings.twoFactorCopyKey,
              child: ZlSwap(
                value: controller.key.isCopied.value,
                child: ZlIcon(
                  controller.key.isCopied.value ? ZlIcons.check : ZlIcons.copy,
                  color: controller.key.isCopied.value ? c.success : c.brand,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
