import 'package:flutter/material.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugKycSection extends StatelessWidget {
  const DebugKycSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DebugSectionHeader(context.strings.debugSectionKyc),
        DebugChoiceRow<MockKycReview>(
          title: context.strings.debugKycReview,
          values: MockKycReview.values,
          selected: MockSwitches.kycReview,
          labelOf: (value) => context.strings.debugLabel(value.name),
        ),
        DebugToggleRow(title: context.strings.debugKycSubmitFails, value: MockSwitches.kycSubmitFails),
      ],
    );
  }
}
