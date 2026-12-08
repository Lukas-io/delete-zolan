import 'package:flutter/material.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/view/debug/widgets/debug_app_section.dart';
import 'package:zolan/view/debug/widgets/debug_business_section.dart';
import 'package:zolan/view/debug/widgets/debug_device_section.dart';
import 'package:zolan/view/debug/widgets/debug_kyc_section.dart';
import 'package:zolan/view/debug/widgets/debug_payments_section.dart';
import 'package:zolan/view/debug/widgets/debug_screen_section.dart';
import 'package:zolan/view/debug/widgets/debug_session_section.dart';

class SecuritySwitchesScreen extends StatelessWidget {
  const SecuritySwitchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.debugTitle),
      bottom: ZlButton(
        label: context.strings.debugReset,
        variant: ZlButtonVariant.outlined,
        onPressed: MockSwitches.reset,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          const DebugSessionSection(),
          const DebugDeviceSection(),
          const DebugPaymentsSection(),
          const DebugKycSection(),
          const DebugAppSection(),
          const DebugScreenSection(),
          const DebugBusinessSection(),
          const SizedBox(height: ZlSpace.s4),
          Text(context.strings.debugResetNote, style: context.type.small.copyWith(color: context.colors.inkSubtle)),
          const SizedBox(height: ZlSpace.s4),
        ],
      ),
    );
  }
}
