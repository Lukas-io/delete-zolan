import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

Future<bool> showGuardNoticeSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String primaryLabel,
  String? secondaryLabel,
  ZlIcons icon = ZlIcons.warning,
}) async {
  final result = await showZlSheet<bool>(
    context,
    builder: (sheetContext) => _GuardNoticeBody(
      icon: icon,
      title: title,
      body: body,
      primaryLabel: primaryLabel,
      secondaryLabel: secondaryLabel,
      onPrimary: () => Navigator.of(sheetContext).pop(true),
      onSecondary: () => Navigator.of(sheetContext).pop(false),
    ),
  );
  return result ?? false;
}

class _GuardNoticeBody extends StatelessWidget {
  const _GuardNoticeBody({
    required this.icon,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
  });

  static const double _badge = 56;

  final ZlIcons icon;
  final String title;
  final String body;
  final String primaryLabel;
  final String? secondaryLabel;
  final ZlTapCallback onPrimary;
  final ZlTapCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ZlSpace.s5),
        Center(
          child: Container(
            width: _badge,
            height: _badge,
            decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: ZlIcon(icon, size: ZlSize.iconBar, color: c.ink),
          ),
        ),
        const SizedBox(height: ZlSpace.s4),
        Text(title, textAlign: TextAlign.center, style: context.type.h5),
        const SizedBox(height: ZlSpace.s1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s4),
          child: Text(
            body,
            textAlign: TextAlign.center,
            style: context.type.body.copyWith(color: c.inkSubtle),
          ),
        ),
        const SizedBox(height: ZlSpace.s6),
        ZlButton(label: primaryLabel, onPressed: onPrimary),
        if (secondaryLabel != null) ...[
          const SizedBox(height: ZlSpace.s4),
          ZlButton(label: secondaryLabel!, onPressed: onSecondary, variant: ZlButtonVariant.gray),
        ],
      ],
    );
  }
}
