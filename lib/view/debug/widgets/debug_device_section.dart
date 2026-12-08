import 'package:flutter/material.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/security/zl_integrity_policy.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugDeviceSection extends StatelessWidget {
  const DebugDeviceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DebugSectionHeader(context.strings.debugSectionDevice),
        DebugChoiceRow<MockDeviceIntegrity>(
          title: context.strings.debugDeviceIntegrity,
          values: MockDeviceIntegrity.values,
          selected: MockSwitches.deviceIntegrity,
          labelOf: (value) => context.strings.debugLabel(value.name),
        ),
        DebugToggleRow(title: context.strings.debugIsNewDevice, value: MockSwitches.isNewDevice),
        DebugChoiceRow<MockBiometrics>(
          title: context.strings.debugBiometrics,
          values: MockBiometrics.values,
          selected: MockSwitches.biometrics,
          labelOf: (value) => context.strings.debugLabel(value.name),
        ),
        DebugInfoRow(title: context.strings.debugIntegrityResponse, value: ZlIntegrityPolicy.selected.name),
      ],
    );
  }
}
