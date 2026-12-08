import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

// TODO(design): N54 Terms & Privacy Policy is one row, a sheet with both pages stands in
Future<void> showLegalSheet(BuildContext context) {
  return showZlSheet<void>(
    context,
    title: context.strings.accountTermsAndPrivacyRow,
    builder: (sheetContext) {
      void open(String route) {
        Navigator.of(sheetContext).pop();
        context.push(route);
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZlListRow(
            leading: const ZlRowIcon(ZlIcons.document),
            title: context.strings.accountTermsTitle,
            isTitleMedium: true,
            onTap: () => open(AccountRoutes.terms),
          ),
          ZlListRow(
            leading: const ZlRowIcon(ZlIcons.shield),
            title: context.strings.accountPrivacyTitle,
            isTitleMedium: true,
            onTap: () => open(AccountRoutes.privacy),
          ),
        ],
      );
    },
  );
}
