import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/view/wallet/widgets/wallet_art_sheet_body.dart';

Future<void> showWalletAccountCreatedSheet(BuildContext context, {required String body}) {
  return showZlSheet<void>(
    context,
    builder: (sheetContext) => WalletArtSheetBody(
      art: WalletArtKind.success,
      title: context.strings.walletAccountCreatedTitle,
      body: body,
      primaryLabel: context.strings.commonDone,
      onPrimary: () => Navigator.of(sheetContext).pop(),
    ),
  );
}
