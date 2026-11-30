import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/session_copy.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

const Duration _toastDuration = Duration(seconds: 6);

Worker bindSessionEndToast(SessionController session) {
  return ever<ZlSessionEndReason?>(session.endReason, (reason) {
    final message = reason == null ? null : SessionCopy.endedMessage(reason);
    if (message != null) ZlToast.show(message, tone: ZlToastTone.danger, duration: _toastDuration);
  });
}
