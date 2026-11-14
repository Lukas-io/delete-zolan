import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/view/wallet/widgets/wallet_art_sheet_body.dart';

Future<void> showWalletVerifySheet(BuildContext context) async {
  final shouldVerify = await showZlSheet<bool>(
    context,
    builder: (sheetContext) => WalletArtSheetBody(
      art: WalletArtKind.verify,
      title: WalletCopy.verifyAccountTitle,
      body: WalletCopy.kycBody,
      bodyMaxWidth: WalletArtSheetBody.narrowBodyWidth,
      primaryLabel: WalletCopy.verify,
      onPrimary: () => Navigator.of(sheetContext).pop(true),
      secondaryLabel: WalletCopy.doThisLater,
      onSecondary: () => Navigator.of(sheetContext).pop(false),
    ),
  );
  if (shouldVerify == true && context.mounted) context.push(HomeRoutes.kyc);
}

Future<void> showWalletAccountCreatedSheet(BuildContext context, {required String body}) {
  return showZlSheet<void>(
    context,
    builder: (sheetContext) => WalletArtSheetBody(
      art: WalletArtKind.success,
      title: WalletCopy.accountCreatedTitle,
      body: body,
      primaryLabel: WalletCopy.done,
      onPrimary: () => Navigator.of(sheetContext).pop(),
    ),
  );
}
