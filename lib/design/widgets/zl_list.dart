import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_divider.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_switch.dart';

class ZlRowIcon extends StatelessWidget {
  const ZlRowIcon(this.icon, {super.key, this.color, this.background});

  final ZlIcons icon;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: ZlSize.leading,
      height: ZlSize.leading,
      decoration: BoxDecoration(color: background ?? c.fill, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: ZlIcon(icon, size: ZlSize.iconField, color: color ?? c.ink),
    );
  }
}

class ZlListRow extends StatelessWidget {
  const ZlListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showsDivider = false,
    this.showsChevron = true,
    this.titleColor,
    this.isDense = false,
    this.isTitleMedium = false,
    this.subtitleMaxLines = 1,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showsDivider;
  final bool showsChevron;
  final Color? titleColor;
  final bool isDense;
  final bool isTitleMedium;
  final int subtitleMaxLines;

  static const double dividerIndent = ZlSize.leading + ZlSpace.s3;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final trail = trailing ?? (onTap != null && showsChevron ? ZlIcon(ZlIcons.chevronRight, color: c.inkPlaceholder) : null);
    final text = Padding(
      padding: EdgeInsets.symmetric(vertical: isDense ? ZlSpace.s2h : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (isTitleMedium ? context.type.bodyMedium : context.type.bodyBold).copyWith(color: titleColor),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              maxLines: subtitleMaxLines,
              overflow: TextOverflow.ellipsis,
              style: context.type.bodyMedium.copyWith(color: c.inkSubtle),
            ),
        ],
      ),
    );
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: ZlSpace.s3)],
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null,
            ),
            child: Row(
              children: [
                Expanded(child: text),
                if (trail != null) ...[const SizedBox(width: ZlSpace.s3), trail],
              ],
            ),
          ),
        ),
      ],
    );
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ZlSize.row),
      child: Align(alignment: Alignment.centerLeft, child: row),
    );
    return Semantics(
      button: onTap != null,
      label: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: onTap != null,
      child: onTap == null ? body : ZlPressable.row(onTap: onTap, child: body),
    );
  }
}

class ZlToggleRow extends StatelessWidget {
  const ZlToggleRow({
    super.key,
    required this.title,
    required this.isOn,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.showsDivider = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool isOn;
  final ValueChanged<bool>? onChanged;
  final bool showsDivider;

  @override
  Widget build(BuildContext context) {
    return ZlListRow(
      title: title,
      subtitle: subtitle,
      leading: leading,
      showsDivider: showsDivider,
      trailing: ZlSwitch(label: title, isOn: isOn, onChanged: onChanged),
      onTap: onChanged == null ? null : () => onChanged!(!isOn),
    );
  }
}

class ZlSectionHeader extends StatelessWidget {
  const ZlSectionHeader({super.key, required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: context.type.bodyLgBold)),
          ),
          if (action != null)
            ZlPressable.text(
              onTap: onAction,
              child: Text(action!, style: context.type.bodyBold.copyWith(color: c.brand)),
            ),
        ],
      ),
    );
  }
}

class ZlDetailRow extends StatelessWidget {
  const ZlDetailRow({
    super.key,
    required this.label,
    this.value,
    this.valueWidget,
    this.showsDivider = true,
    this.valueColor,
  });

  final String label;
  final String? value;
  final Widget? valueWidget;
  final bool showsDivider;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.type.bodyMedium.copyWith(color: c.inkSubtle)),
            const SizedBox(width: ZlSpace.s4),
            Expanded(
              child: Align(
                alignment: Alignment.topRight,
                child:
                    valueWidget ??
                    Text(
                      value ?? '',
                      textAlign: TextAlign.right,
                      style: context.type.bodyMedium.copyWith(color: valueColor ?? c.ink),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ZlCopyRow extends StatelessWidget {
  const ZlCopyRow({super.key, required this.label, required this.value, required this.onCopy, this.showsDivider = true});

  final String label;
  final String value;
  final VoidCallback onCopy;
  final bool showsDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.type.bodyMedium.copyWith(color: c.inkMuted)),
                  const SizedBox(height: 2),
                  Text(value, style: context.type.bodyLgBold),
                ],
              ),
            ),
            const SizedBox(width: ZlSpace.s3),
            ZlPressable.text(onTap: onCopy, child: ZlIcon(ZlIcons.copy, color: c.brand)),
          ],
        ),
      ),
    );
  }
}

class ZlListGroupDivider extends StatelessWidget {
  const ZlListGroupDivider({super.key});

  @override
  Widget build(BuildContext context) => const ZlDivider();
}
