import 'package:flutter/material.dart';
import 'package:zolan/core/copy/kyb_copy.dart';
import 'package:zolan/core/services/zl_file_picker.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

Future<ZlPickedFile?> chooseKybFile(BuildContext context) async {
  final source = await showZlSheet<ZlFileSource>(
    context,
    title: KybCopy.chooseFile,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SourceRow(icon: ZlIcons.camera, title: KybCopy.takePhoto, source: ZlFileSource.camera, sheet: sheetContext),
        _SourceRow(
          icon: ZlIcons.images,
          title: KybCopy.chooseFromLibrary,
          source: ZlFileSource.library,
          sheet: sheetContext,
        ),
        _SourceRow(
          icon: ZlIcons.folder,
          title: KybCopy.chooseFromFile,
          source: ZlFileSource.files,
          sheet: sheetContext,
        ),
      ],
    ),
  );
  if (source == null) return null;
  return ZlFilePicker.pick(source);
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.icon, required this.title, required this.source, required this.sheet});

  final ZlIcons icon;
  final String title;
  final ZlFileSource source;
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
