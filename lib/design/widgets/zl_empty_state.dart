import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_balanced_text.dart';
import 'package:zolan/design/widgets/zl_button.dart';

class ZlEmptyState extends StatelessWidget {
  const ZlEmptyState({
    super.key,
    required this.title,
    this.body,
    this.icon = ZlIcons.history,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.symmetric(vertical: ZlSpace.s6),
    this.height,
  });

  final String title;
  final String? body;
  final ZlIcons icon;
  final String? actionLabel;
  final ZlTapCallback? onAction;
  final EdgeInsets padding;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: padding,
      child: SizedBox(
        height: height,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZlIcon(icon, size: ZlSize.iconField, color: c.inkPlaceholder),
              const SizedBox(height: ZlSpace.s3),
              ZlBalancedText(title, style: context.type.bodyMedium),
              if (body != null) ...[
                const SizedBox(height: 4),
                ZlBalancedText(body!, style: context.type.caption.copyWith(color: c.inkSubtle)),
              ],
              if (actionLabel != null) ...[
                const SizedBox(height: ZlSpace.s3),
                ZlButton(label: actionLabel!, onPressed: onAction, size: ZlButtonSize.compact, isBlock: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
