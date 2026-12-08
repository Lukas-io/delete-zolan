import 'package:flutter/material.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugScreenSection extends StatelessWidget {
  const DebugScreenSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DebugSectionHeader(DebugCopy.sectionScreen),
        DebugToggleRow(title: DebugCopy.forceCaptured, value: MockSwitches.forceCaptured),
        DebugToggleRow(title: DebugCopy.mismatchedAddress, value: MockSwitches.mismatchedDepositAddress),
        DebugToggleRow(title: DebugCopy.permissionsUnavailable, value: MockSwitches.permissionsUnavailable),
        for (final action in GuardedAction.values) DebugDenialRow(action: action),
      ],
    );
  }
}
