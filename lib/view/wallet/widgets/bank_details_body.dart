import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_account_field_labels.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/security/zl_clipboard.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_share_origin.dart';
import 'package:zolan/model/wallet/account_field.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/view/wallet/widgets/wallet_info_row.dart';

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
        for (final field in fields)
          WalletInfoRow(
            label: context.strings.accountFieldLabel(field),
            value: context.strings.accountFieldValue(field),
            onCopy: field.isCopyable
                ? () => ZlClipboard.copyWithFeedback(
                    context.strings.accountFieldLabel(field),
                    context.strings.accountFieldValue(field),
                    toast: field.kind == AccountFieldKind.accountNumber
                        ? context.strings.walletAccountNumberCopied
                        : null,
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

String shareTextOf(BuildContext context, Wallet wallet, List<AccountField> fields) {
  final details = [
    for (final field in fields)
      '${context.strings.accountFieldLabel(field)}: ${context.strings.accountFieldValue(field)}',
  ].join('\n');
  return context.strings.walletShareMessage(wallet.currency.code, details);
}
