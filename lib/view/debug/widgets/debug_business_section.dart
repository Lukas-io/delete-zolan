import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/core/data/mock_kyb_verifier.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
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
        DebugSectionHeader(context.strings.debugSectionBusiness),
        DebugToggleRow(title: context.strings.debugKybSubmitFails, value: MockSwitches.kybSubmitFails),
        DebugToggleRow(title: context.strings.debugKybAutoVerify, value: MockSwitches.kybAutoVerify),
        DebugToggleRow(title: context.strings.debugTeamAddFails, value: MockSwitches.teamAddFails),
        DebugToggleRow(title: context.strings.debugTeamEmpty, value: MockSwitches.teamEmpty),
        const SizedBox(height: ZlSpace.s2),
        ZlButton(
          label: context.strings.debugVerifyBusinessNow,
          variant: ZlButtonVariant.outlined,
          onPressed: Get.find<MockKybVerifier>().approveNow,
        ),
      ],
    );
  }
}
