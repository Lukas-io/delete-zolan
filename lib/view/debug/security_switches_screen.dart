import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/mock_kyb_verifier.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/security/zl_integrity_policy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_divider.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/design/widgets/zl_switch.dart';
import 'package:zolan/model/common/payment_channel.dart';

// TODO(api): deposits arrive by webhook, this only exists to test the mock ledger
Future<void> _simulateDeposit() async {
  await Get.find<WalletRepository>().checkForDeposit(MockCurrencies.ngn);
  await Get.find<WalletController>().load(isQuiet: true);
}

class SecuritySwitchesScreen extends StatelessWidget {
  const SecuritySwitchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: DebugCopy.title),
      bottom: ZlButton(label: DebugCopy.reset, variant: ZlButtonVariant.outlined, onPressed: MockSwitches.reset),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          const _SectionHeader(DebugCopy.sectionSession),
          Obx(
            () => _ChoiceRow<MockSessionOutcome>(
              title: DebugCopy.sessionOutcome,
              values: MockSessionOutcome.values,
              selected: MockSwitches.sessionOutcome.value,
              labelOf: DebugCopy.label,
              onSelect: (value) => MockSwitches.sessionOutcome.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.persistSession,
              isOn: MockSwitches.persistSession.value,
              onChanged: (value) => MockSwitches.persistSession.value = value,
            ),
          ),
          Obx(
            () => _ChoiceRow<Duration>(
              title: DebugCopy.lockTimeout,
              values: const [MockSwitches.lockTimeoutDefault, MockSwitches.lockTimeoutShort],
              selected: MockSwitches.lockTimeout.value,
              labelOf: (value) => value == MockSwitches.lockTimeoutShort ? DebugCopy.seconds5 : DebugCopy.seconds60,
              onSelect: (value) => MockSwitches.lockTimeout.value = value,
            ),
          ),
          Obx(
            () => _ChoiceRow<int>(
              title: DebugCopy.pinLockAfter,
              values: const [MockSwitches.pinLockAfterDefault, MockSwitches.pinLockAfterShort],
              selected: MockSwitches.pinLockAfter.value,
              labelOf: (value) => value == MockSwitches.pinLockAfterShort ? DebugCopy.attempts2 : DebugCopy.attempts5,
              onSelect: (value) => MockSwitches.pinLockAfter.value = value,
            ),
          ),
          const _SectionHeader(DebugCopy.sectionDevice),
          Obx(
            () => _ChoiceRow<MockDeviceIntegrity>(
              title: DebugCopy.deviceIntegrity,
              values: MockDeviceIntegrity.values,
              selected: MockSwitches.deviceIntegrity.value,
              labelOf: DebugCopy.label,
              onSelect: (value) => MockSwitches.deviceIntegrity.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.isNewDevice,
              isOn: MockSwitches.isNewDevice.value,
              onChanged: (value) => MockSwitches.isNewDevice.value = value,
            ),
          ),
          Obx(
            () => _ChoiceRow<MockBiometrics>(
              title: DebugCopy.biometrics,
              values: MockBiometrics.values,
              selected: MockSwitches.biometrics.value,
              labelOf: DebugCopy.label,
              onSelect: (value) => MockSwitches.biometrics.value = value,
            ),
          ),
          _InfoRow(title: DebugCopy.integrityResponse, value: ZlIntegrityPolicy.selected.name),
          const _SectionHeader(DebugCopy.sectionPayments),
          Obx(
            () => _ChoiceRow<MockSendOutcome>(
              title: DebugCopy.sendOutcome,
              values: MockSendOutcome.values,
              selected: MockSwitches.sendOutcome.value,
              labelOf: DebugCopy.label,
              onSelect: (value) => MockSwitches.sendOutcome.value = value,
            ),
          ),
          Obx(
            () => _ChoiceRow<MockPayeeName>(
              title: DebugCopy.payeeName,
              values: MockPayeeName.values,
              selected: MockSwitches.payeeName.value,
              labelOf: DebugCopy.label,
              onSelect: (value) => MockSwitches.payeeName.value = value,
            ),
          ),
          Obx(
            () => _MultiChoiceRow<PaymentChannel>(
              title: DebugCopy.disabledChannels,
              values: PaymentChannel.values,
              selected: MockSwitches.disabledChannels.value,
              labelOf: PaymentCopy.channelLabel,
              onToggle: MockSwitches.toggleChannel,
            ),
          ),
          const _SectionHeader(DebugCopy.sectionKyc),
          Obx(
            () => _ChoiceRow<MockKycReview>(
              title: DebugCopy.kycReview,
              values: MockKycReview.values,
              selected: MockSwitches.kycReview.value,
              labelOf: DebugCopy.label,
              onSelect: (value) => MockSwitches.kycReview.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.kycSubmitFails,
              isOn: MockSwitches.kycSubmitFails.value,
              onChanged: (value) => MockSwitches.kycSubmitFails.value = value,
            ),
          ),
          const _SectionHeader(DebugCopy.sectionApp),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.forceUpdate,
              isOn: MockSwitches.forceUpdate.value,
              onChanged: (value) => MockSwitches.forceUpdate.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.maintenance,
              isOn: MockSwitches.maintenance.value,
              onChanged: (value) => MockSwitches.maintenance.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.convertDisabled,
              isOn: MockSwitches.convertDisabled.value,
              onChanged: (value) => MockSwitches.convertDisabled.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.usdAccountComingSoon,
              isOn: MockSwitches.usdAccountComingSoon.value,
              onChanged: (value) => MockSwitches.usdAccountComingSoon.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.configNotice,
              isOn: MockSwitches.configNotice.value,
              onChanged: (value) => MockSwitches.configNotice.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.twoFactorInvalidCode,
              isOn: MockSwitches.twoFactorInvalidCode.value,
              onChanged: (value) => MockSwitches.twoFactorInvalidCode.value = value,
            ),
          ),
          const SizedBox(height: ZlSpace.s2),
          ZlButton(label: DebugCopy.simulateDeposit, variant: ZlButtonVariant.outlined, onPressed: _simulateDeposit),
          const _SectionHeader(DebugCopy.sectionScreen),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.forceCaptured,
              isOn: MockSwitches.forceCaptured.value,
              onChanged: (value) => MockSwitches.forceCaptured.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.mismatchedAddress,
              isOn: MockSwitches.mismatchedDepositAddress.value,
              onChanged: (value) => MockSwitches.mismatchedDepositAddress.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.permissionsUnavailable,
              isOn: MockSwitches.permissionsUnavailable.value,
              onChanged: (value) => MockSwitches.permissionsUnavailable.value = value,
            ),
          ),
          for (final action in GuardedAction.values)
            Obx(
              () => _DenialRow(
                action: action,
                selected: MockSwitches.deniedActions.value[action],
                onSelect: (reason) => MockSwitches.setDenial(action, reason),
              ),
            ),
          const _SectionHeader(DebugCopy.sectionBusiness),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.kybSubmitFails,
              isOn: MockSwitches.kybSubmitFails.value,
              onChanged: (value) => MockSwitches.kybSubmitFails.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.kybAutoVerify,
              isOn: MockSwitches.kybAutoVerify.value,
              onChanged: (value) => MockSwitches.kybAutoVerify.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.teamAddFails,
              isOn: MockSwitches.teamAddFails.value,
              onChanged: (value) => MockSwitches.teamAddFails.value = value,
            ),
          ),
          Obx(
            () => _ToggleRow(
              title: DebugCopy.teamEmpty,
              isOn: MockSwitches.teamEmpty.value,
              onChanged: (value) => MockSwitches.teamEmpty.value = value,
            ),
          ),
          const SizedBox(height: ZlSpace.s2),
          ZlButton(
            label: DebugCopy.verifyBusinessNow,
            variant: ZlButtonVariant.outlined,
            onPressed: Get.find<MockKybVerifier>().approveNow,
          ),
          const SizedBox(height: ZlSpace.s4),
          Text(DebugCopy.resetNote, style: context.type.small.copyWith(color: context.colors.inkSubtle)),
          const SizedBox(height: ZlSpace.s4),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: ZlSpace.group, bottom: ZlSpace.s2),
      child: Text(title, style: context.type.h6.copyWith(color: context.colors.brand)),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
          child: Row(
            children: [
              Expanded(child: Text(title, style: context.type.bodyBold)),
              Text(value, style: context.type.body.copyWith(color: context.colors.inkSubtle)),
            ],
          ),
        ),
        const ZlDivider(),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({required this.title, required this.isOn, required this.onChanged});

  final String title;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
          child: Row(
            children: [
              Expanded(child: Text(title, style: context.type.bodyBold)),
              ZlSwitch(label: title, isOn: isOn, onChanged: onChanged),
            ],
          ),
        ),
        const ZlDivider(),
      ],
    );
  }
}

class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelect,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    return _ChipGroup(
      title: title,
      chips: [
        for (final value in values)
          ZlChip(
            label: labelOf(value),
            style: value == selected ? ZlChipStyle.selected : ZlChipStyle.outlined,
            onTap: () => onSelect(value),
          ),
      ],
    );
  }
}

class _DenialRow extends StatelessWidget {
  const _DenialRow({required this.action, required this.selected, required this.onSelect});

  final GuardedAction action;
  final MockDenialReason? selected;
  final ValueChanged<MockDenialReason?> onSelect;

  @override
  Widget build(BuildContext context) {
    return _ChipGroup(
      title: '${DebugCopy.deniedActions}: ${DebugCopy.label(action)}',
      chips: [
        ZlChip(
          label: DebugCopy.allowed,
          style: selected == null ? ZlChipStyle.selected : ZlChipStyle.outlined,
          onTap: () => onSelect(null),
        ),
        for (final reason in MockDenialReason.values)
          ZlChip(
            label: DebugCopy.label(reason),
            style: reason == selected ? ZlChipStyle.selected : ZlChipStyle.outlined,
            onTap: () => onSelect(reason),
          ),
      ],
    );
  }
}

class _MultiChoiceRow<T> extends StatelessWidget {
  const _MultiChoiceRow({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onToggle,
  });

  final String title;
  final List<T> values;
  final Set<T> selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onToggle;

  @override
  Widget build(BuildContext context) {
    return _ChipGroup(
      title: title,
      chips: [
        for (final value in values)
          ZlChip(
            label: labelOf(value),
            style: selected.contains(value) ? ZlChipStyle.selected : ZlChipStyle.outlined,
            onTap: () => onToggle(value),
          ),
      ],
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({required this.title, required this.chips});

  final String title;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: ZlSpace.s3, bottom: ZlSpace.s2),
          child: Text(title, style: context.type.bodyBold),
        ),
        Wrap(spacing: ZlSpace.s2, runSpacing: ZlSpace.s2, children: chips),
        const SizedBox(height: ZlSpace.s3),
        const ZlDivider(),
      ],
    );
  }
}
