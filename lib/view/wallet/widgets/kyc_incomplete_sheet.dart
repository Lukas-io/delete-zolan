import 'package:flutter/material.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/view/wallet/widgets/wallet_art_sheet_body.dart';

Future<bool> showKycIncompleteSheet(BuildContext context) async {
  final result = await showZlSheet<bool>(
    context,
    builder: (sheetContext) => WalletArtSheetBody(
      art: WalletArtKind.kyc,
      title: WalletCopy.kycIncompleteTitle,
      body: WalletCopy.kycIncompleteBody,
      primaryLabel: WalletCopy.verify,
      onPrimary: () => Navigator.of(sheetContext).pop(true),
    ),
  );
  return result ?? false;
}
