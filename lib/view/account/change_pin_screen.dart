import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/change_pin_controller.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/model/account/pin_step.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> with ZlNoticeListener<ChangePinScreen> {
  final ChangePinController _security = Get.find<ChangePinController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_security.notice);
  }

  Future<void> _submit(String pin) async {
    final isChanged = await _security.submitPin(pin);
    if (isChanged && mounted) context.pop();
  }

  (String, String) _copy(PinStep step) => switch (step) {
    PinStep.current => (context.strings.accountCurrentPinTitle, context.strings.accountCurrentPinBody),
    PinStep.created => (context.strings.accountNewPinTitle, context.strings.accountNewPinBody),
    PinStep.confirm => (context.strings.accountConfirmPinTitle, context.strings.accountConfirmPinBody),
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final (title, subtitle) = _copy(_security.pinStep.value);
      return ZlPinScaffold(
        title: title,
        subtitle: subtitle,
        error: accountFieldText(context.strings, _security.pinError.value),
        errorSignal: _security.pinErrorCount.value,
        isLoading: _security.isCheckingPin.value,
        onChanged: _security.clearPinError,
        onCompleted: _submit,
      );
    });
  }
}
