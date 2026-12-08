import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/view/wallet/widgets/wallet_art_sheet_body.dart';

Future<bool> showKycIncompleteSheet(BuildContext context) async {
  final result = await showZlSheet<bool>(
    context,
    builder: (sheetContext) => WalletArtSheetBody(
      art: WalletArtKind.kyc,
      title: context.strings.walletKycIncompleteTitle,
      body: context.strings.walletKycIncompleteBody,
      primaryLabel: context.strings.walletVerify,
      onPrimary: () => Navigator.of(sheetContext).pop(true),
    ),
  );
  return result ?? false;
}
