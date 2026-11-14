import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';

class WalletArtSheetBody extends StatelessWidget {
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
  });

  final WalletArtKind art;
  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool isPrimaryLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ZlSpace.s5),
        Center(child: WalletArt(art)),
        const SizedBox(height: ZlSpace.s5),
        Text(title, textAlign: TextAlign.center, style: context.type.h5),
        const SizedBox(height: ZlSpace.s1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s8),
          child: Text(body, textAlign: TextAlign.center, style: context.type.body.copyWith(color: c.inkSubtle)),
        ),
        const SizedBox(height: ZlSpace.s6),
        ZlButton(label: primaryLabel, onPressed: onPrimary, isLoading: isPrimaryLoading),
        if (secondaryLabel != null) ...[
          const SizedBox(height: ZlSpace.s4),
          ZlButton(label: secondaryLabel!, onPressed: onSecondary, variant: ZlButtonVariant.gray),
        ],
      ],
    );
  }
}
