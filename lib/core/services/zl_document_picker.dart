import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/model/common/app_config.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';

enum ZlDocumentSource { camera, library, files }

class ZlDocumentPicker {
  const ZlDocumentPicker();

  UploadRules get _rules => ZlRemoteConfig.to.uploads;

  Future<KycUpload?> pick({ZlDocumentSource source = ZlDocumentSource.library}) async {
    final path = await _guarded(() => _path(source));
    return path == null ? null : await _describe(path);
  }

  Future<String?> pickPhoto({required ZlDocumentSource source}) {
    return _guarded(() async {
      final picked = await ImagePicker().pickImage(
        source: _imageSource(source),
        maxWidth: _rules.photoMaxWidth,
        imageQuality: _rules.imageQuality,
      );
      return picked?.path;
    });
  }

  Future<String?> _guarded(Future<String?> Function() pick) async {
    ZlAppLock.pauseFor(ZlLockPolicy.externalLinkPause);
    try {
      return await pick();
    } finally {
      ZlAppLock.endPause();
    }
  }

  Future<String?> _path(ZlDocumentSource source) async {
    if (source == ZlDocumentSource.files) {
      final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: _rules.acceptedExtensions);
      return file?.path;
    }
    final picked = await ImagePicker().pickImage(
      source: _imageSource(source),
      maxWidth: _rules.documentMaxWidth,
      imageQuality: _rules.imageQuality,
    );
    return picked?.path;
  }

  ImageSource _imageSource(ZlDocumentSource source) {
    return source == ZlDocumentSource.camera ? ImageSource.camera : ImageSource.gallery;
  }

  Future<KycUpload> _describe(String path) async {
    return KycUpload(name: path.split(Platform.pathSeparator).last, sizeBytes: await File(path).length(), path: path);
  }
}
