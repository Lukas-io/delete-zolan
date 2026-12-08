import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

const Duration _toastDuration = Duration(seconds: 6);

Worker bindSessionEndToast(SessionController session) {
  return ever<ZlSessionEndReason?>(session.endReason, (reason) {
    final message = reason == null ? null : ZlL10n.strings.sessionEnded(reason.name);
    if (message != null && message.isNotEmpty) {
      ZlToast.show(message, tone: ZlToastTone.danger, duration: _toastDuration);
    }
  });
}
