import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/core/copy/security_copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/security/zl_clipboard.dart';
import 'package:zolan/core/validation/zl_crypto_address.dart';
import 'package:zolan/core/validation/zl_validation.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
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
  const BankDetailsBody({
    super.key,
    required this.fields,
    this.onShare,
    this.onShareFrom,
    this.shareLabel = WalletCopy.shareDetails,
    this.isShareLoading = false,
  });

  final List<AccountField> fields;
  final VoidCallback? onShare;
  final ValueChanged<Rect?>? onShareFrom;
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
        Builder(
          builder: (buttonContext) => ZlButton(
            label: shareLabel,
            onPressed: () => onShareFrom != null ? onShareFrom!(zlShareOriginOf(buttonContext)) : onShare?.call(),
            variant: ZlButtonVariant.secondary,
            isLoading: isShareLoading,
          ),
        ),
      ],
    );
  }
}

class StablecoinDetailsBody extends StatelessWidget {
  const StablecoinDetailsBody({super.key, required this.wallet});

  static const double qrSize = 180;

  final Wallet wallet;

  String get _address => MockSwitches.depositAddressOf(wallet.accountDetails?.walletAddress ?? '');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final network = wallet.accountDetails?.network;
    final check = ZlCryptoAddress.validate(address: _address, network: network);
    if (!check.isValid) return _AddressRefused(check: check);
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
        Text(
          _address,
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: c.inkSubtle),
        ),
        if (network != null) ...[
          const SizedBox(height: ZlSpace.s2),
          Text(
            '${WalletCopy.network}: $network',
            textAlign: TextAlign.center,
            style: context.type.bodyMedium.copyWith(color: c.inkMuted),
          ),
        ],
        const SizedBox(height: ZlSpace.s4),
        Builder(
          builder: (buttonContext) => ZlButton(
            label: WalletCopy.shareDetails,
            variant: ZlButtonVariant.secondary,
            onPressed: () =>
                shareText(WalletCopy.shareMessage(wallet.currency, _address), origin: zlShareOriginOf(buttonContext)),
          ),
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

class _AddressRefused extends StatelessWidget {
  const _AddressRefused({required this.check});

  final ZlValidation check;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s6),
      child: Text(
        check.message ?? '',
        textAlign: TextAlign.center,
        style: context.type.body.copyWith(color: context.colors.danger),
      ),
    );
  }
}

String shareTextOf(Wallet wallet, List<AccountField> fields) {
  final details = [for (final field in fields) '${field.label}: ${field.value}'].join('\n');
  return WalletCopy.shareMessage(wallet.currency, details);
}
