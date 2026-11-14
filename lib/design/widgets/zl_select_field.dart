import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlSelectField extends StatelessWidget {
  const ZlSelectField({
    super.key,
    this.label,
    this.value,
    this.placeholder,
    this.leading,
    this.helper,
    this.error,
    this.onTap,
  });

  final String? label;
  final String? value;
  final String? placeholder;
  final Widget? leading;
  final String? helper;
  final String? error;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[ZlFieldLabel(label!), const SizedBox(height: ZlSpace.s1)],
        Semantics(
          button: true,
          label: label,
          value: value,
          child: ZlPressable.text(
            onTap: onTap,
            child: ZlFieldFrame(
              height: ZlSize.field + 2,
              hasError: error != null,
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: ZlSpace.s2h)],
                  Expanded(
                    child: Text(
                      value ?? placeholder ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.bodyMedium.copyWith(color: value == null ? c.inkPlaceholder : c.ink),
                    ),
                  ),
                  const SizedBox(width: ZlSpace.s2h),
                  ZlIcon(ZlIcons.chevronDown, size: ZlSize.iconField, color: c.inkPlaceholder),
                ],
              ),
            ),
          ),
        ),
        if (helper != null || error != null) ...[
          const SizedBox(height: ZlSpace.s1),
          ZlFieldHelper(helper: helper, error: error),
        ],
      ],
    );
  }
}
