import 'package:flutter/material.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugKycSection extends StatelessWidget {
  const DebugKycSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DebugSectionHeader(DebugCopy.sectionKyc),
        DebugChoiceRow<MockKycReview>(
          title: DebugCopy.kycReview,
          values: MockKycReview.values,
          selected: MockSwitches.kycReview,
          labelOf: DebugCopy.label,
        ),
        DebugToggleRow(title: DebugCopy.kycSubmitFails, value: MockSwitches.kycSubmitFails),
      ],
    );
  }
}
