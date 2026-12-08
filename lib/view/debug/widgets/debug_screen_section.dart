import 'package:flutter/material.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugScreenSection extends StatelessWidget {
  const DebugScreenSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DebugSectionHeader(context.strings.debugSectionScreen),
        DebugToggleRow(title: context.strings.debugForceCaptured, value: MockSwitches.forceCaptured),
        DebugToggleRow(title: context.strings.debugMismatchedAddress, value: MockSwitches.mismatchedDepositAddress),
        DebugToggleRow(title: context.strings.debugPermissionsUnavailable, value: MockSwitches.permissionsUnavailable),
        for (final action in GuardedAction.values) DebugDenialRow(action: action),
      ],
    );
  }
}
