import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/bank_account_form_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/copy/withdraw_copy.dart';
import 'package:zolan/core/services/zl_money_auth_flow.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/view/wallet/widgets/bank_picker_sheet.dart';

class AddBankAccountScreen extends StatefulWidget {
  const AddBankAccountScreen({super.key});

  @override
  State<AddBankAccountScreen> createState() => _AddBankAccountScreenState();
}

class _AddBankAccountScreenState extends State<AddBankAccountScreen> {
  final BankAccountFormController _form = Get.find<BankAccountFormController>();
  final ZlMoneyAuthFlow _authFlow = const ZlMoneyAuthFlow(
    action: GuardedAction.addBankAccount,
    title: StepUpCopy.convertPinTitle,
    subtitle: StepUpCopy.addBankAccountPinSubtitle,
  );
  late final ZlRxText _name = ZlRxText(_form.accountName);
  late final Worker _landing;

  @override
  void initState() {
    super.initState();
    _landing = ever(_form.accountName, (name) {
      if (name.isNotEmpty) ZlHaptics.landed();
    });
  }

  @override
  void dispose() {
    _landing.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickBank() async {
    final picked = await showBankPickerSheet(context, _form);
    if (picked != null) _form.chooseBank(picked);
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final outcome = await _authFlow.submit(context, _form.save);
    if (outcome.isFinished && mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(),
      bottom: Obx(
        () => ZlButton(label: Copy.save, onPressed: _form.canSave ? _save : null, isLoading: _form.isSaving.value),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZlLargeTitle(WithdrawCopy.addAccountTitle, style: context.type.h4).zlEnter(context),
            const SizedBox(height: ZlSpace.s1),
            Text(
              WithdrawCopy.nameNote(_form.fullName),
              style: context.type.bodyMedium.copyWith(color: context.colors.inkSubtle),
            ),
            const SizedBox(height: ZlSpace.s6),
            Obx(
              () => ZlTextField(
                label: WithdrawCopy.accountNumber,
                placeholder: WithdrawCopy.accountNumberPlaceholder,
                sensitivity: ZlFieldSensitivity.financial,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                maxLength: _form.accountRule.value?.maxLength,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                error: moneyFieldText(_form.accountError.value),
                onChanged: _form.setAccountNumber,
              ),
            ),
            const SizedBox(height: ZlSpace.s4),
            Obx(
              () => ZlSelectField(
                label: WithdrawCopy.bankName,
                value: _form.bank.value,
                placeholder: WithdrawCopy.bankPlaceholder,
                onTap: _pickBank,
              ),
            ),
            const SizedBox(height: ZlSpace.s4),
            // TODO(design) N32: add account validation errors (bad number, name does not match the profile, already saved)
            // TODO(design) N76: account name lookup loading and failure states
            Obx(
              () => ZlTextField(
                label: WithdrawCopy.accountName,
                placeholder: WithdrawCopy.accountNamePlaceholder,
                sensitivity: ZlFieldSensitivity.personal,
                readOnly: true,
                controller: _name.controller,
                error: _form.lookupError.value,
                trailing: _form.isResolvingName.value
                    ? ZlSpinner(color: context.colors.inkSubtle, size: ZlSize.iconField)
                    : null,
              ),
            ),
          ],
        ),
      ),
    ).shielded('add_bank_account');
  }
}
