import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_balanced_text.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_modal_backdrop.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

Future<T?> showZlSheet<T>(
  BuildContext context, {
  String? title,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool hasClose = true,
  EdgeInsets padding = const EdgeInsets.fromLTRB(ZlSpace.s4, 0, ZlSpace.s4, ZlSpace.s4),
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final navigator = Navigator.of(context, rootNavigator: true);
  final localizations = MaterialLocalizations.of(context);
  return navigator.push(
    ZlSheetRoute<T>(
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      backgroundColor: Colors.transparent,
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(localizations.bottomSheetLabel),
      capturedThemes: InheritedTheme.capture(from: context, to: navigator.context),
      sheetAnimationStyle: ZlMotion.sheet(context),
      builder: (sheetContext) => ZlSheet(
        title: title,
        hasClose: hasClose && title != null,
        padding: padding,
        onClose: () => Navigator.of(sheetContext).pop(),
        child: builder(sheetContext),
      ),
    ),
  );
}

Future<bool> showZlConfirmSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String cancelLabel = Copy.cancel,
  bool isDestructive = false,
}) async {
  if (isDestructive) ZlHaptics.warning();
  final result = await showZlSheet<bool>(
    context,
    builder: (sheetContext) => ZlConfirmSheetBody(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      isDestructive: isDestructive,
      onConfirm: () => Navigator.of(sheetContext).pop(true),
      onCancel: () => Navigator.of(sheetContext).pop(false),
    ),
  );
  return result ?? false;
}

class ZlConfirmSheetBody extends StatelessWidget {
  const ZlConfirmSheetBody({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    required this.onCancel,
    this.isDestructive = false,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: ZlSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZlBalancedText(title, textAlign: TextAlign.start, style: context.type.h5),
          const SizedBox(height: ZlSpace.s1),
          ZlBalancedText(
            body,
            textAlign: TextAlign.start,
            style: context.type.body.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: ZlSpace.s6),
          ZlButton(
            label: confirmLabel,
            onPressed: onConfirm,
            variant: isDestructive ? ZlButtonVariant.destructive : ZlButtonVariant.primary,
          ),
          const SizedBox(height: ZlSpace.s4),
          ZlButton(label: cancelLabel, onPressed: onCancel, variant: ZlButtonVariant.outlined),
        ],
      ),
    );
  }
}

class ZlSheet extends StatelessWidget {
  const ZlSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.hasClose = true,
    this.padding = const EdgeInsets.fromLTRB(ZlSpace.s4, 0, ZlSpace.s4, ZlSpace.s4),
  });

  final String? title;
  final Widget child;
  final VoidCallback? onClose;
  final bool hasClose;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height - media.viewInsets.bottom - media.padding.top - ZlSpace.s2;
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Container(
          constraints: BoxConstraints(maxHeight: maxHeight * 0.92),
          decoration: BoxDecoration(
            color: c.surface1,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(ZlRadius.sheet)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: ZlSpace.s2, bottom: ZlSpace.s1),
                child: _Handle(),
              ),
              if (title != null)
                SizedBox(
                  height: ZlSize.topBar,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(header: true, child: Text(title!, style: context.type.h6)),
                        ),
                        if (hasClose)
                          Semantics(
                            button: true,
                            label: Copy.close,
                            excludeSemantics: true,
                            child: ZlPressable.text(
                              onTap: onClose,
                              child: SizedBox.square(
                                dimension: ZlSize.leading,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: ZlIcon(ZlIcons.close, size: ZlSize.iconField, color: c.ink),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              Flexible(
                child: SingleChildScrollView(
                  padding: padding.copyWith(
                    bottom: media.viewInsets.bottom > 0
                        ? padding.bottom
                        : math.max(padding.bottom, media.padding.bottom),
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: ZlSize.sheetHandleWidth,
      height: ZlSize.sheetHandleHeight,
      decoration: BoxDecoration(color: context.colors.line, borderRadius: BorderRadius.circular(ZlRadius.full)),
    ),
  );
}
