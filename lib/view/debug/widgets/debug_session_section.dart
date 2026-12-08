import 'package:flutter/material.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugSessionSection extends StatelessWidget {
  const DebugSessionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DebugSectionHeader(context.strings.debugSectionSession),
        DebugChoiceRow<MockSessionOutcome>(
          title: context.strings.debugSessionOutcome,
          values: MockSessionOutcome.values,
          selected: MockSwitches.sessionOutcome,
          labelOf: (value) => context.strings.debugLabel(value.name),
        ),
        DebugToggleRow(title: context.strings.debugPersistSession, value: MockSwitches.persistSession),
        DebugChoiceRow<Duration>(
          title: context.strings.debugLockTimeout,
          values: [MockSwitches.lockTimeoutDefault, MockSwitches.lockTimeoutShort],
          selected: MockSwitches.lockTimeout,
          labelOf: (value) => _lockTimeoutLabel(context, value),
        ),
        DebugChoiceRow<int>(
          title: context.strings.debugPinLockAfter,
          values: [MockSwitches.pinLockAfterDefault, MockSwitches.pinLockAfterShort],
          selected: MockSwitches.pinLockAfter,
          labelOf: (value) => _pinLockLabel(context, value),
        ),
      ],
    );
  }
}

String _lockTimeoutLabel(BuildContext context, Duration value) {
  return value == MockSwitches.lockTimeoutShort ? context.strings.debugSeconds5 : context.strings.debugSeconds60;
}

String _pinLockLabel(BuildContext context, int value) =>
    value == MockSwitches.pinLockAfterShort ? context.strings.debugAttempts2 : context.strings.debugAttempts5;
