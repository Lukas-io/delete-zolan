import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/kyc_flow_controller.dart';
import 'package:zolan/core/copy/kyc_copy.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_progress_bar.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/kyc/kyc_form.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class KycQuestionnaireScreen extends StatefulWidget {
  const KycQuestionnaireScreen({super.key});

  @override
  State<KycQuestionnaireScreen> createState() => _KycQuestionnaireScreenState();
}

class _KycQuestionnaireScreenState extends State<KycQuestionnaireScreen> with ZlNoticeListener<KycQuestionnaireScreen> {
  final KycFlowController _flow = Get.find<KycFlowController>();
  final Map<String, TextEditingController> _texts = {};

  @override
  void initState() {
    super.initState();
    listenForNotices(_flow.notice);
  }

  @override
  void dispose() {
    for (final controller in _texts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _textController(String id) =>
      _texts.putIfAbsent(id, () => TextEditingController(text: _flow.textOf(id)));

  void _back() {
    if (!_flow.back() && context.canPop()) context.pop();
  }

  Future<void> _continue() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final isDone = await _flow.next();
    // TODO(design): N3 submitted, in review, approved and rejected screens, the flow returns to Home after the last page
    if (isDone && mounted) context.pop(true);
  }

  Future<void> _pick(KycField field) {
    return showZlSheet<void>(
      context,
      title: field.sheetTitle,
      padding: const EdgeInsets.fromLTRB(ZlSpace.s4, 0, ZlSpace.s4, ZlSpace.s2),
      builder: (sheetContext) => _OptionList(flow: _flow, field: field, close: () => Navigator.of(sheetContext).pop()),
    );
  }

  Widget _fieldView(KycField field) {
    switch (field.kind) {
      case KycFieldKind.text:
        return ZlTextField(
          label: field.label,
          placeholder: field.placeholder,
          controller: _textController(field.id),
          sensitivity: ZlFieldSensitivity.personal,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (value) => _flow.setText(field.id, value),
        );
      case KycFieldKind.yesNo:
        return _YesNo(
          label: field.label,
          value: _flow.textOf(field.id),
          onChanged: (isYes) => _flow.setYesNo(field.id, isYes),
        );
      case KycFieldKind.single:
      case KycFieldKind.multi:
        return ZlSelectField(
          label: field.label,
          value: _flow.summaryOf(field),
          placeholder: field.placeholder,
          onTap: () => _pick(field),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: ZlScaffold(
        appBar: ZlAppBar(onBack: _back),
        bottom: Obx(
          () => ZlButton(
            label: KycCopy.continueLabel,
            isLoading: _flow.isSaving.value,
            onPressed: _flow.canContinue ? _continue : null,
          ),
        ),
        body: Obx(() {
          final page = _flow.page;
          final fields = _flow.visibleFields;
          return SingleChildScrollView(
            key: ValueKey(_flow.step.value),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZlProgressBar(value: _flow.progress),
                const SizedBox(height: ZlSpace.s4),
                ZlLargeTitle(page.title, style: context.type.h4).zlEnter(context),
                const SizedBox(height: ZlSpace.s6),
                for (var i = 0; i < fields.length; i++) ...[
                  _fieldView(fields[i]).zlEnter(context, index: i + 1),
                  const SizedBox(height: ZlSpace.s4),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _OptionList extends StatelessWidget {
  const _OptionList({required this.flow, required this.field, required this.close});

  final KycFlowController flow;
  final KycField field;
  final VoidCallback close;

  bool get _isMulti => field.kind == KycFieldKind.multi;

  void _tap(String option) {
    if (_isMulti) {
      flow.toggle(field.id, option);
      return;
    }
    flow.setText(field.id, option);
    close();
  }

  bool _isChecked(String option) => _isMulti ? flow.listOf(field.id).contains(option) : flow.textOf(field.id) == option;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in field.options)
            ZlPressable.row(
              onTap: () => _tap(option),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: ZlSize.field + ZlSpace.s4),
                child: Row(
                  children: [
                    Expanded(child: Text(option, style: context.type.bodyMedium)),
                    const SizedBox(width: ZlSpace.s3),
                    IgnorePointer(
                      child: ZlCheckbox(isChecked: _isChecked(option), isSquare: _isMulti),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _YesNo extends StatelessWidget {
  const _YesNo({required this.label, required this.value, required this.onChanged});

  final String label;
  final String? value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.type.bodyMedium),
        const SizedBox(height: ZlSpace.s2),
        Row(
          children: [
            Expanded(
              child: _Choice(label: KycCopy.yes, isSelected: value == KycForm.yes, onTap: () => onChanged(true)),
            ),
            const SizedBox(width: ZlSpace.s3),
            Expanded(
              child: _Choice(label: KycCopy.no, isSelected: value == KycForm.no, onTap: () => onChanged(false)),
            ),
          ],
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: AnimatedContainer(
          duration: ZlMotion.of(context, ZlMotion.quick),
          height: ZlSize.field,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
          decoration: BoxDecoration(
            color: c.surface1,
            borderRadius: BorderRadius.circular(ZlRadius.md),
            border: Border.all(color: isSelected ? c.brand : c.line),
          ),
          child: Row(
            children: [
              Expanded(child: Text(label, style: context.type.bodyMedium)),
              IgnorePointer(child: ZlCheckbox(isChecked: isSelected)),
            ],
          ),
        ),
      ),
    );
  }
}
