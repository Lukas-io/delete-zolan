import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/controller/auth/session_controller.dart';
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
import 'package:zolan/design/widgets/zl_pin_sheet.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_tap_away.dart';
import 'package:zolan/model/account/delete_reason.dart';
import 'package:zolan/design/widgets/zl_text_area.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/view/common/zl_rx_text.dart';

// TODO(design): N58 delete account failure states and which of the two entry points is final
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final DeleteAccountController _controller = Get.find<DeleteAccountController>();
  final SessionController _session = Get.find<SessionController>();
  late final ZlRxText _otherText = ZlRxText(_controller.otherText);

  @override
  void initState() {
    super.initState();
    _controller.loadReasons();
  }

  @override
  void dispose() {
    _otherText.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final isConfirmed = await _confirmDeletion();
    if (isConfirmed != true || !mounted) return;
    await showZlPinSheet<bool>(
      context,
      title: SessionCopy.deletePinTitle,
      subtitle: SessionCopy.deletePinBody,
      onSubmit: _submitPin,
    );
  }

  Future<bool?> _confirmDeletion() {
    return showZlSheet<bool>(
      context,
      title: AccountCopy.deleteConfirmTitle,
      builder: (sheetContext) => _ConfirmDeleteBody(onConfirm: () => Navigator.of(sheetContext).pop(true)),
    );
  }

  Future<ZlPinSheetResult<bool>> _submitPin(String pin) async {
    final isDeleted = await _controller.delete(pin);
    if (isDeleted) return const ZlPinSheetResult.done(true);
    final error = accountFieldText(_controller.pinError.value);
    return error == null ? const ZlPinSheetResult.cancel() : ZlPinSheetResult.retry(error);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final firstName = _session.user.value?.firstName ?? '';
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
                for (final reason in _controller.reasons)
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
                      controller: _otherText.controller,
                      sensitivity: ZlFieldSensitivity.free,
                      onChanged: (value) => _controller.otherText.value = value,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottom: Obx(() => ZlButton(label: Copy.continueLabel, onPressed: _controller.canContinue ? _continue : null)),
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
              IgnorePointer(child: ZlCheckbox(isChecked: isSelected)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmDeleteBody extends StatefulWidget {
  const _ConfirmDeleteBody({required this.onConfirm});

  final VoidCallback onConfirm;

  @override
  State<_ConfirmDeleteBody> createState() => _ConfirmDeleteBodyState();
}

class _ConfirmDeleteBodyState extends State<_ConfirmDeleteBody> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AccountCopy.deleteConfirmBody, style: context.type.body.copyWith(color: context.colors.inkMuted)),
        const SizedBox(height: ZlSpace.s4),
        ZlTextField(
          controller: _text,
          placeholder: AccountCopy.deleteConfirmPlaceholder,
          sensitivity: ZlFieldSensitivity.free,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: ZlSpace.s6),
        ListenableBuilder(
          listenable: _text,
          builder: (context, _) => ZlButton(
            label: AccountCopy.deleteTitle,
            variant: ZlButtonVariant.destructive,
            onPressed: _text.text.trim().toLowerCase() == AccountCopy.deleteConfirmWord ? widget.onConfirm : null,
          ),
        ),
      ],
    );
  }
}
