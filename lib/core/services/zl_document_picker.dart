import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';

enum ZlDocumentSource { camera, library, files }

class ZlDocumentPicker {
  const ZlDocumentPicker();

  static const List<String> acceptedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  Future<KycUpload?> pick({ZlDocumentSource source = ZlDocumentSource.library}) async {
    ZlAppLock.pauseFor(ZlLockPolicy.externalLinkPause);
    try {
      final path = await _path(source);
      return path == null ? null : await _describe(path);
    } finally {
      ZlAppLock.endPause();
    }
  }

  Future<String?> _path(ZlDocumentSource source) async {
    switch (source) {
      case ZlDocumentSource.camera:
        return (await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 2048, imageQuality: 85))?.path;
      case ZlDocumentSource.library:
        return (await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2048, imageQuality: 85))?.path;
      case ZlDocumentSource.files:
        final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: acceptedExtensions);
        return file?.path;
    }
  }

  Future<KycUpload> _describe(String path) async {
    return KycUpload(name: path.split(Platform.pathSeparator).last, sizeBytes: await File(path).length(), path: path);
  }
}
