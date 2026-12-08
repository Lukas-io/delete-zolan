import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/data/mock_kyb_verifier.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugBusinessSection extends StatelessWidget {
  const DebugBusinessSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DebugSectionHeader(DebugCopy.sectionBusiness),
        DebugToggleRow(title: DebugCopy.kybSubmitFails, value: MockSwitches.kybSubmitFails),
        DebugToggleRow(title: DebugCopy.kybAutoVerify, value: MockSwitches.kybAutoVerify),
        DebugToggleRow(title: DebugCopy.teamAddFails, value: MockSwitches.teamAddFails),
        DebugToggleRow(title: DebugCopy.teamEmpty, value: MockSwitches.teamEmpty),
        const SizedBox(height: ZlSpace.s2),
        ZlButton(
          label: DebugCopy.verifyBusinessNow,
          variant: ZlButtonVariant.outlined,
          onPressed: Get.find<MockKybVerifier>().approveNow,
        ),
      ],
    );
  }
}
