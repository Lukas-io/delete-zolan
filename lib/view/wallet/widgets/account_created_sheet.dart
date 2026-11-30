import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/view/wallet/widgets/wallet_art_sheet_body.dart';

Future<void> showWalletAccountCreatedSheet(BuildContext context, {required String body}) {
  return showZlSheet<void>(
    context,
    builder: (sheetContext) => WalletArtSheetBody(
      art: WalletArtKind.success,
      title: WalletCopy.accountCreatedTitle,
      body: body,
      primaryLabel: Copy.done,
      onPrimary: () => Navigator.of(sheetContext).pop(),
    ),
  );
}
