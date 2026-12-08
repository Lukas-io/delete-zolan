import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/security/zl_clipboard.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

typedef ZlCopyBuilder = Widget Function(BuildContext context, bool isCopied, VoidCallback copy);

class ZlCopyAction extends StatefulWidget {
  const ZlCopyAction({super.key, required this.value, required this.builder});

  final String value;
  final ZlCopyBuilder builder;

  @override
  State<ZlCopyAction> createState() => _ZlCopyActionState();
}

class _ZlCopyActionState extends State<ZlCopyAction> {
  bool _isCopied = false;
  Timer? _reset;

  Future<void> _copy() async {
    final isDone = await ZlClipboard.copySensitive(widget.value);
    if (!mounted) return;
    if (!isDone) {
      ZlToast.error(context.strings.securityCopyFailed);
      return;
    }
    ZlHaptics.success();
    _reset?.cancel();
    setState(() => _isCopied = true);
    _reset = Timer(ZlMotion.copyConfirmation, () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isCopied, _copy);
}

class ZlCopyIconButton extends StatelessWidget {
  const ZlCopyIconButton({super.key, required this.value, required this.semanticLabel});

  final String value;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlCopyAction(
      value: value,
      builder: (context, isCopied, copy) => Semantics(
        button: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: ZlPressable.text(
          onTap: copy,
          child: ZlSwap(
            value: isCopied,
            child: ZlIcon(isCopied ? ZlIcons.check : ZlIcons.copy, color: isCopied ? c.success : c.brand),
          ),
        ),
      ),
    );
  }
}
