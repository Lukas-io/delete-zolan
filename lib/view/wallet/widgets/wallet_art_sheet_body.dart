import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_balanced_text.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';

class WalletArtSheetBody extends StatelessWidget {
  static const double narrowBodyWidth = 233;

  const WalletArtSheetBody({
    super.key,
    required this.art,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.isPrimaryLoading = false,
    this.bodyMaxWidth,
    this.content,
  });

  final WalletArtKind art;
  final String title;
  final String body;
  final String primaryLabel;
  final ZlTapCallback? onPrimary;
  final String? secondaryLabel;
  final ZlTapCallback? onSecondary;
  final bool isPrimaryLoading;
  final double? bodyMaxWidth;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ZlSpace.s5 + ZlSpace.s2),
        Center(child: WalletArt(art)),
        ZlBalancedText(title, style: context.type.h5),
        const SizedBox(height: ZlSpace.s1),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: bodyMaxWidth ?? double.infinity),
            child: ZlBalancedText(body, style: context.type.body.copyWith(color: c.inkSubtle)),
          ),
        ),
        const SizedBox(height: ZlSpace.s6),
        if (content != null) ...[content!, const SizedBox(height: ZlSpace.s6)],
        ZlButton(label: primaryLabel, onPressed: onPrimary, isLoading: isPrimaryLoading),
        if (secondaryLabel != null) ...[
          const SizedBox(height: ZlSpace.s4),
          ZlButton(label: secondaryLabel!, onPressed: onSecondary, variant: ZlButtonVariant.gray),
        ],
      ],
    );
  }
}
