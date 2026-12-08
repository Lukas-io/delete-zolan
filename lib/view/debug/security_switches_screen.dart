import 'package:flutter/material.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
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
      appBar: const ZlAppBar(title: DebugCopy.title),
      bottom: ZlButton(label: DebugCopy.reset, variant: ZlButtonVariant.outlined, onPressed: MockSwitches.reset),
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
          Text(DebugCopy.resetNote, style: context.type.small.copyWith(color: context.colors.inkSubtle)),
          const SizedBox(height: ZlSpace.s4),
        ],
      ),
    );
  }
}
