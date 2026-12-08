import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/core/copy/security_copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/security/zl_clipboard.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_share_origin.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/wallet/account_field.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/view/wallet/widgets/wallet_info_row.dart';

Future<void> copyToClipboard(String label, String value, {String? toast}) async {
  final isCopied = await ZlClipboard.copySensitive(value);
  if (isCopied) {
    ZlHaptics.success();
    ZlToast.success(toast ?? WalletCopy.copied(label));
  } else {
    ZlToast.error(SecurityCopy.copyFailed);
  }
}

Future<void> shareText(String text, {Rect? origin}) {
  return SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
}

class BankDetailsBody extends StatelessWidget {
  const BankDetailsBody({super.key, required this.fields, required this.actionLabel, required this.onAction});

  final List<AccountField> fields;
  final String actionLabel;
  final ValueChanged<Rect?> onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < fields.length; i++)
          WalletInfoRow(
            label: fields[i].label,
            value: fields[i].value,
            onCopy: fields[i].isCopyable
                ? () => copyToClipboard(
                    fields[i].label,
                    fields[i].value,
                    toast: fields[i].label == WalletCopy.accountNumber ? WalletCopy.accountNumberCopied : null,
                  )
                : null,
          ),
        const SizedBox(height: ZlSpace.s4),
        Builder(
          builder: (buttonContext) => ZlButton(
            label: actionLabel,
            onPressed: () => onAction(zlShareOriginOf(buttonContext)),
            variant: ZlButtonVariant.secondary,
          ),
        ),
      ],
    );
  }
}

String shareTextOf(Wallet wallet, List<AccountField> fields) {
  final details = [for (final field in fields) '${field.label}: ${field.value}'].join('\n');
  return WalletCopy.shareMessage(wallet.currency, details);
}
