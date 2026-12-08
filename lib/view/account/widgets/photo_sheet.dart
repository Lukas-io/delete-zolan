import 'package:flutter/material.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/services/zl_document_picker.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

// TODO(api): S14 draft 34, the photo is stored on the device only
Future<void> showPhotoSheet(BuildContext context, AccountController account) async {
  final source = await showZlSheet<ZlDocumentSource>(
    context,
    title: context.strings.accountChoosePhoto,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZlListRow(
          leading: const ZlRowIcon(ZlIcons.camera),
          title: context.strings.accountTakePhoto,
          isTitleMedium: true,
          showsChevron: false,
          onTap: () => Navigator.of(sheetContext).pop(ZlDocumentSource.camera),
        ),
        ZlListRow(
          leading: const ZlRowIcon(ZlIcons.document),
          title: context.strings.accountChooseFromLibrary,
          isTitleMedium: true,
          showsChevron: false,
          onTap: () => Navigator.of(sheetContext).pop(ZlDocumentSource.library),
        ),
      ],
    ),
  );
  if (source == null) return;
  final path = await pickImagePath(source);
  if (path != null) await account.savePhoto(path);
}

Future<String?> pickImagePath(ZlDocumentSource source) async {
  try {
    return await const ZlDocumentPicker().pickPhoto(source: source);
  } on Object {
    ZlToast.error(ZlL10n.strings.accountPhotoFailed);
    return null;
  }
}
