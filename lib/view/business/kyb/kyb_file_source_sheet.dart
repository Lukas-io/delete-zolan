import 'package:flutter/material.dart';
import 'package:zolan/core/copy/kyb_copy.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/services/zl_document_picker.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

Future<KycUpload?> chooseKybFile(BuildContext context) async {
  final source = await showZlSheet<ZlDocumentSource>(
    context,
    title: KybCopy.chooseFile,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SourceRow(icon: ZlIcons.camera, title: KybCopy.takePhoto, source: ZlDocumentSource.camera, sheet: sheetContext),
        _SourceRow(
          icon: ZlIcons.images,
          title: KybCopy.chooseFromLibrary,
          source: ZlDocumentSource.library,
          sheet: sheetContext,
        ),
        _SourceRow(
          icon: ZlIcons.folder,
          title: KybCopy.chooseFromFile,
          source: ZlDocumentSource.files,
          sheet: sheetContext,
        ),
      ],
    ),
  );
  if (source == null) return null;
  try {
    return await const ZlDocumentPicker().pick(source: source);
  } on Object {
    ZlToast.error(Copy.fileUnavailable);
    return null;
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.icon, required this.title, required this.source, required this.sheet});

  final ZlIcons icon;
  final String title;
  final ZlDocumentSource source;
  final BuildContext sheet;

  @override
  Widget build(BuildContext context) {
    return ZlListRow(
      leading: ZlIcon(icon, color: context.colors.brand),
      title: title,
      isTitleMedium: true,
      showsChevron: false,
      onTap: () {
        ZlHaptics.selectionChanged();
        Navigator.of(sheet).pop(source);
      },
    );
  }
}
