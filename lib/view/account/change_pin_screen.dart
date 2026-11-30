import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/security_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/model/account/pin_step.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> with ZlNoticeListener<ChangePinScreen> {
  final SecurityController _security = Get.find<SecurityController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_security.notice);
    _security.resetPin();
  }

  Future<void> _submit(String pin) async {
    final isChanged = await _security.submitPin(pin);
    if (isChanged && mounted) context.pop();
  }

  (String, String) _copy(PinStep step) => switch (step) {
    PinStep.current => (AccountCopy.currentPinTitle, AccountCopy.currentPinBody),
    PinStep.created => (AccountCopy.newPinTitle, AccountCopy.newPinBody),
    PinStep.confirm => (AccountCopy.confirmPinTitle, AccountCopy.confirmPinBody),
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final (title, subtitle) = _copy(_security.pinStep.value);
      return ZlPinScaffold(
        title: title,
        subtitle: subtitle,
        error: accountFieldText(_security.pinError.value),
        errorSignal: _security.pinErrorCount.value,
        isLoading: _security.isCheckingPin.value,
        onChanged: _security.clearPinError,
        onCompleted: _submit,
      );
    });
  }
}
