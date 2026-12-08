import 'package:flutter/material.dart';
import 'package:zolan/core/services/zl_document_picker.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

Future<KycUpload?> chooseKybFile(BuildContext context) async {
  final source = await showZlSheet<ZlDocumentSource>(
    context,
    title: context.strings.kybChooseFile,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SourceRow(
          icon: ZlIcons.camera,
          title: context.strings.kybTakePhoto,
          source: ZlDocumentSource.camera,
          sheet: sheetContext,
        ),
        _SourceRow(
          icon: ZlIcons.images,
          title: context.strings.kybChooseFromLibrary,
          source: ZlDocumentSource.library,
          sheet: sheetContext,
        ),
        _SourceRow(
          icon: ZlIcons.folder,
          title: context.strings.kybChooseFromFile,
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
    ZlToast.error(ZlL10n.strings.commonFileUnavailable);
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
