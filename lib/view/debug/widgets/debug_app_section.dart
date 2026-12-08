import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/debug/debug_controller.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugAppSection extends StatelessWidget {
  const DebugAppSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DebugSectionHeader(DebugCopy.sectionApp),
        DebugToggleRow(title: DebugCopy.forceUpdate, value: MockSwitches.forceUpdate),
        DebugToggleRow(title: DebugCopy.maintenance, value: MockSwitches.maintenance),
        DebugToggleRow(title: DebugCopy.convertDisabled, value: MockSwitches.convertDisabled),
        DebugToggleRow(title: DebugCopy.usdAccountComingSoon, value: MockSwitches.usdAccountComingSoon),
        DebugToggleRow(title: DebugCopy.configNotice, value: MockSwitches.configNotice),
        DebugToggleRow(title: DebugCopy.twoFactorInvalidCode, value: MockSwitches.twoFactorInvalidCode),
        const SizedBox(height: ZlSpace.s2),
        ZlButton(
          label: DebugCopy.simulateDeposit,
          variant: ZlButtonVariant.outlined,
          onPressed: Get.find<DebugController>().simulateDeposit,
        ),
      ],
    );
  }
}
