import 'package:flutter/material.dart';
import 'package:zolan/controller/kyc/kyc_flow_controller.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/design/widgets/zl_upload_box.dart';
import 'package:zolan/model/kyc/kyc_form.dart';
import 'package:zolan/view/kyc/widgets/kyc_yes_no.dart';
import 'package:zolan/design/widgets/zl_option_sheet.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class KycFieldView extends StatelessWidget {
  const KycFieldView({super.key, required this.flow, required this.field});

  final KycFlowController flow;
  final KycField field;

  @override
  Widget build(BuildContext context) {
    return switch (field.kind) {
      KycFieldKind.text => _KycTextInput(flow: flow, field: field),
      KycFieldKind.yesNo => KycYesNo(
        label: field.label,
        value: flow.textOf(field.id),
        onChanged: (isYes) => flow.setText(field.id, isYes ? context.strings.kycYes : context.strings.kycNo),
      ),
      KycFieldKind.single || KycFieldKind.multi => _select(context),
      KycFieldKind.upload => _upload(context),
      KycFieldKind.checklist => _KycChecklist(flow: flow, field: field),
    };
  }

  Widget _select(BuildContext context) {
    final selected = field.optionOf(flow.textOf(field.id));
    final flag = selected?.flagAsset;
    return ZlSelectField(
      label: field.label,
      value: flow.summaryOf(field),
      placeholder: field.placeholder,
      leading: flag == null ? null : ZlFlag(asset: flag, size: ZlSize.flagRow),
      onTap: () => _pickOption(context),
    );
  }

  Future<void> _pickOption(BuildContext context) async {
    final isMulti = field.kind == KycFieldKind.multi;
    final picked = await showZlOptionSheet<KycOption>(
      context,
      title: field.sheetTitle,
      options: field.options,
      labelOf: (option) => option.label,
      selected: field.optionOf(flow.textOf(field.id)),
      leadingOf: (option) {
        final flag = option.flagAsset;
        return flag == null ? null : ZlFlag(asset: flag, size: ZlSize.flagRow);
      },
      isChecked: isMulti ? (option) => flow.listOf(field.id).contains(option.label) : null,
      onToggle: isMulti ? (option) => flow.toggle(field.id, option.label) : null,
    );
    if (picked != null && !isMulti) flow.setText(field.id, picked.label);
  }

  Widget _upload(BuildContext context) {
    final upload = flow.answers.uploadOf(field.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZlFieldLabel(flow.labelOf(field)),
        const SizedBox(height: ZlSpace.s1),
        ZlUploadBox(
          prompt: context.strings.kycUploadFile,
          hint: context.strings.kycUploadFormats,
          onPick: () => flow.pickUpload(field),
          fileName: upload?.name,
          fileSize: upload?.sizeLabel,
          removeLabel: context.strings.kycRemoveFile,
          onRemove: () => flow.removeUpload(field),
        ),
      ],
    );
  }
}

class _KycTextInput extends StatefulWidget {
  const _KycTextInput({required this.flow, required this.field});

  final KycFlowController flow;
  final KycField field;

  @override
  State<_KycTextInput> createState() => _KycTextInputState();
}

class _KycTextInputState extends State<_KycTextInput> {
  late final TextEditingController _controller = TextEditingController(text: widget.flow.textOf(widget.field.id));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ZlTextField(
      label: widget.field.label,
      placeholder: widget.field.placeholder,
      controller: _controller,
      sensitivity: ZlFieldSensitivity.personal,
      textCapitalization: TextCapitalization.sentences,
      onChanged: (value) => widget.flow.setText(widget.field.id, value),
    );
  }
}

class _KycChecklist extends StatelessWidget {
  const _KycChecklist({required this.flow, required this.field});

  final KycFlowController flow;
  final KycField field;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final option in field.options)
          Padding(
            padding: const EdgeInsets.only(bottom: ZlSpace.s4),
            child: ZlPressable.text(
              onTap: () {
                ZlHaptics.toggled();
                flow.toggle(field.id, option.label);
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IgnorePointer(
                    child: ZlCheckbox(isChecked: flow.listOf(field.id).contains(option.label), isSquare: true),
                  ),
                  const SizedBox(width: ZlSpace.s3),
                  Expanded(child: Text(option.label, style: context.type.bodyMedium)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
