import 'package:flutter/material.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugSessionSection extends StatelessWidget {
  const DebugSessionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DebugSectionHeader(DebugCopy.sectionSession),
        DebugChoiceRow<MockSessionOutcome>(
          title: DebugCopy.sessionOutcome,
          values: MockSessionOutcome.values,
          selected: MockSwitches.sessionOutcome,
          labelOf: DebugCopy.label,
        ),
        DebugToggleRow(title: DebugCopy.persistSession, value: MockSwitches.persistSession),
        DebugChoiceRow<Duration>(
          title: DebugCopy.lockTimeout,
          values: [MockSwitches.lockTimeoutDefault, MockSwitches.lockTimeoutShort],
          selected: MockSwitches.lockTimeout,
          labelOf: _lockTimeoutLabel,
        ),
        DebugChoiceRow<int>(
          title: DebugCopy.pinLockAfter,
          values: [MockSwitches.pinLockAfterDefault, MockSwitches.pinLockAfterShort],
          selected: MockSwitches.pinLockAfter,
          labelOf: _pinLockLabel,
        ),
      ],
    );
  }
}

String _lockTimeoutLabel(Duration value) {
  return value == MockSwitches.lockTimeoutShort ? DebugCopy.seconds5 : DebugCopy.seconds60;
}

String _pinLockLabel(int value) => value == MockSwitches.pinLockAfterShort ? DebugCopy.attempts2 : DebugCopy.attempts5;
