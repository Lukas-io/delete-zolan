import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/debug/debug_controller.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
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
        DebugSectionHeader(context.strings.debugSectionApp),
        DebugToggleRow(title: context.strings.debugForceUpdate, value: MockSwitches.forceUpdate),
        DebugToggleRow(title: context.strings.debugMaintenance, value: MockSwitches.maintenance),
        DebugToggleRow(title: context.strings.debugConvertDisabled, value: MockSwitches.convertDisabled),
        DebugToggleRow(title: context.strings.debugUsdAccountComingSoon, value: MockSwitches.usdAccountComingSoon),
        DebugToggleRow(title: context.strings.debugConfigNotice, value: MockSwitches.configNotice),
        DebugToggleRow(title: context.strings.debugTwoFactorInvalidCode, value: MockSwitches.twoFactorInvalidCode),
        const SizedBox(height: ZlSpace.s2),
        ZlButton(
          label: context.strings.debugSimulateDeposit,
          variant: ZlButtonVariant.outlined,
          onPressed: Get.find<DebugController>().simulateDeposit,
        ),
      ],
    );
  }
}
