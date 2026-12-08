import 'package:flutter/material.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/services/zl_document_picker.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

// TODO(api): S14 draft 34, the photo is stored on the device only
Future<void> showPhotoSheet(BuildContext context, AccountController account) async {
  final source = await showZlSheet<ZlDocumentSource>(
    context,
    title: AccountCopy.choosePhoto,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZlListRow(
          leading: const ZlRowIcon(ZlIcons.camera),
          title: AccountCopy.takePhoto,
          isTitleMedium: true,
          showsChevron: false,
          onTap: () => Navigator.of(sheetContext).pop(ZlDocumentSource.camera),
        ),
        ZlListRow(
          leading: const ZlRowIcon(ZlIcons.document),
          title: AccountCopy.chooseFromLibrary,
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
    ZlToast.error(AccountCopy.photoFailed);
    return null;
  }
}
