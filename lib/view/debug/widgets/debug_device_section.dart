import 'package:flutter/material.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/security/zl_integrity_policy.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugDeviceSection extends StatelessWidget {
  const DebugDeviceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DebugSectionHeader(DebugCopy.sectionDevice),
        DebugChoiceRow<MockDeviceIntegrity>(
          title: DebugCopy.deviceIntegrity,
          values: MockDeviceIntegrity.values,
          selected: MockSwitches.deviceIntegrity,
          labelOf: DebugCopy.label,
        ),
        DebugToggleRow(title: DebugCopy.isNewDevice, value: MockSwitches.isNewDevice),
        DebugChoiceRow<MockBiometrics>(
          title: DebugCopy.biometrics,
          values: MockBiometrics.values,
          selected: MockSwitches.biometrics,
          labelOf: DebugCopy.label,
        ),
        DebugInfoRow(title: DebugCopy.integrityResponse, value: ZlIntegrityPolicy.selected.name),
      ],
    );
  }
}
