import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/account/delete_account_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/copy/session_copy.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_tap_away.dart';
import 'package:zolan/model/account/delete_reason.dart';
import 'package:zolan/design/widgets/zl_text_area.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final DeleteAccountController _controller = Get.find<DeleteAccountController>();
  final AccountController _account = Get.find<AccountController>();
  final TextEditingController _otherText = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.reset();
  }

  @override
  void dispose() {
    _otherText.dispose();
    super.dispose();
  }

  Future<void> _continue() {
    _controller.resetPin();
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => _DeletePinScreen(controller: _controller)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final firstName = _account.profile.value?.firstName ?? '';
    return ZlTapAway(
      child: ZlScaffold(
        appBar: const ZlAppBar(title: AccountCopy.deleteTitle),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, ZlSpace.s6),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${AccountCopy.deleteIntroBefore}$firstName${AccountCopy.deleteIntroAfter}',
                  style: context.type.body.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: ZlSpace.s4),
                for (final reason in DeleteReason.values)
                  _ReasonRow(
                    reason: reason,
                    isSelected: _controller.reason.value == reason,
                    onTap: () => _controller.reason.value = reason,
                  ),
                ZlReveal(
                  isVisible: _controller.reason.value?.isOthers ?? false,
                  child: Padding(
                    padding: const EdgeInsets.only(top: ZlSpace.s2),
                    child: ZlTextArea(
                      controller: _otherText,
                      sensitivity: ZlFieldSensitivity.free,
                      onChanged: (value) => _controller.otherText.value = value,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottom: Obx(
          () => ZlButton(label: AccountCopy.continueLabel, onPressed: _controller.canContinue ? _continue : null),
        ),
      ),
    );
  }
}

class _DeletePinScreen extends StatelessWidget {
  const _DeletePinScreen({required this.controller});

  final DeleteAccountController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlPinScaffold(
        title: SessionCopy.deletePinTitle,
        subtitle: SessionCopy.deletePinBody,
        error: controller.pinError.value,
        errorSignal: controller.pinErrorCount.value,
        isLoading: controller.isDeleting.value,
        onChanged: controller.clearPinError,
        onCompleted: controller.delete,
      ),
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({required this.reason, required this.isSelected, required this.onTap});

  final DeleteReason reason;
  final bool isSelected;
  final VoidCallback onTap;

  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: reason.label,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              Expanded(child: Text(reason.label, style: context.type.bodyMedium)),
              const SizedBox(width: ZlSpace.s3),
              IgnorePointer(child: ZlCheckbox(isChecked: isSelected, size: 24)),
            ],
          ),
        ),
      ),
    );
  }
}
