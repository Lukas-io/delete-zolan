import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/wallet/account_field.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/view/wallet/widgets/wallet_info_row.dart';

Future<void> copyToClipboard(String label, String value, {String? toast}) async {
  await Clipboard.setData(ClipboardData(text: value));
  ZlToast.success(toast ?? WalletCopy.copied(label));
}

Future<void> shareText(String text) {
  return SharePlus.instance.share(ShareParams(text: text));
}

class BankDetailsBody extends StatelessWidget {
  const BankDetailsBody({
    super.key,
    required this.fields,
    required this.onShare,
    this.shareLabel = WalletCopy.shareDetails,
    this.isShareLoading = false,
  });

  final List<AccountField> fields;
  final VoidCallback onShare;
  final String shareLabel;
  final bool isShareLoading;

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
            showsDivider: i < fields.length - 1,
            onCopy: fields[i].isCopyable
                ? () => copyToClipboard(
                    fields[i].label,
                    fields[i].value,
                    toast: fields[i].label == WalletCopy.accountNumber ? WalletCopy.accountNumberCopied : null,
                  )
                : null,
          ),
        const SizedBox(height: ZlSpace.s4),
        ZlButton(label: shareLabel, onPressed: onShare, variant: ZlButtonVariant.secondary, isLoading: isShareLoading),
      ],
    );
  }
}

class StablecoinDetailsBody extends StatelessWidget {
  const StablecoinDetailsBody({super.key, required this.wallet});

  static const double qrSize = 180;

  final Wallet wallet;

  String get _address => wallet.accountDetails?.walletAddress ?? '';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final network = wallet.accountDetails?.network;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: QrImageView(
            data: _address,
            size: qrSize,
            padding: EdgeInsets.zero,
            eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: c.ink),
            dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: c.ink),
          ),
        ),
        const SizedBox(height: ZlSpace.s4),
        Text(_address, textAlign: TextAlign.center, style: context.type.body.copyWith(color: c.inkSubtle)),
        if (network != null) ...[
          const SizedBox(height: ZlSpace.s2),
          Text('${WalletCopy.network}: $network', textAlign: TextAlign.center, style: context.type.bodyMedium.copyWith(color: c.inkMuted)),
        ],
        const SizedBox(height: ZlSpace.s4),
        ZlButton(
          label: WalletCopy.shareDetails,
          variant: ZlButtonVariant.secondary,
          onPressed: () => shareText(WalletCopy.shareMessage(wallet.currency, _address)),
        ),
        const SizedBox(height: ZlSpace.s2h),
        ZlButton(
          label: WalletCopy.copy,
          variant: ZlButtonVariant.outlined,
          onPressed: () => copyToClipboard(WalletCopy.walletAddress, _address, toast: WalletCopy.addressCopied),
        ),
      ],
    );
  }
}

String shareTextOf(Wallet wallet, List<AccountField> fields) {
  final details = [for (final field in fields) '${field.label}: ${field.value}'].join('\n');
  return WalletCopy.shareMessage(wallet.currency, details);
}
