import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/login_controller.dart';
import 'package:zolan/core/copy/lock_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/services/zl_biometric_offer.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

Future<void> completeSignIn(BuildContext context, LoginController controller) async {
  await _offerBiometricUnlock(context);
  if (!context.mounted) return;
  TextInput.finishAutofillContext();
  controller.completeSignIn();
  ZlNav.go(context, HomeRoutes.home);
}

Future<void> _offerBiometricUnlock(BuildContext context) async {
  final offer = Get.find<ZlBiometricOffer>();
  if (!await offer.isDue() || !context.mounted) return;
  await offer.markOffered();
  if (!context.mounted) return;
  final method = offer.methodLabel;
  final isAccepted = await showZlConfirmSheet(
    context,
    title: LockCopy.offerTitle(method),
    body: LockCopy.offerBody(method),
    confirmLabel: LockCopy.offerConfirm,
    cancelLabel: LockCopy.offerLater,
  );
  if (!isAccepted) return;
  if (await offer.accept()) {
    ZlHaptics.success();
  } else {
    ZlToast.error(LockCopy.enableFailed);
  }
}
