import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

enum ZlFileSource { camera, library, files }

class ZlPickedFile {
  const ZlPickedFile({required this.path, required this.name, required this.sizeBytes});

  final String path;
  final String name;
  final int sizeBytes;
}

abstract final class ZlFilePicker {
  static const List<String> acceptedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  static Future<ZlPickedFile?> pick(ZlFileSource source) async {
    ZlAppLock.pauseFor(ZlLockPolicy.externalLinkPause);
    try {
      final path = await _path(source);
      return path == null ? null : await _describe(path);
    } on Object {
      ZlToast.error(Copy.fileUnavailable);
      return null;
    } finally {
      ZlAppLock.endPause();
    }
  }

  static Future<String?> _path(ZlFileSource source) async {
    switch (source) {
      case ZlFileSource.camera:
        return (await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85))?.path;
      case ZlFileSource.library:
        return (await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85))?.path;
      case ZlFileSource.files:
        final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: acceptedExtensions);
        return file?.path;
    }
  }

  static Future<ZlPickedFile> _describe(String path) async {
    final file = File(path);
    return ZlPickedFile(path: path, name: path.split(Platform.pathSeparator).last, sizeBytes: await file.length());
  }
}
