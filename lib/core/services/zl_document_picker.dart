import 'package:image_picker/image_picker.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';

// TODO(design): N51 the upload box names PDF, JPEG and PNG, only images can be picked for now
class ZlDocumentPicker {
  const ZlDocumentPicker();

  Future<KycUpload?> pick() async {
    ZlAppLock.pauseFor(ZlLockPolicy.externalLinkPause);
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2048, imageQuality: 85);
      if (picked == null) return null;
      return KycUpload(name: picked.name, sizeBytes: await picked.length(), path: picked.path);
    } finally {
      ZlAppLock.endPause();
    }
  }
}
