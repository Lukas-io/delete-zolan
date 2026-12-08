import 'package:flutter/material.dart';
import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugPaymentsSection extends StatelessWidget {
  const DebugPaymentsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DebugSectionHeader(DebugCopy.sectionPayments),
        DebugChoiceRow<MockSendOutcome>(
          title: DebugCopy.sendOutcome,
          values: MockSendOutcome.values,
          selected: MockSwitches.sendOutcome,
          labelOf: DebugCopy.label,
        ),
        DebugChoiceRow<MockPayeeName>(
          title: DebugCopy.payeeName,
          values: MockPayeeName.values,
          selected: MockSwitches.payeeName,
          labelOf: DebugCopy.label,
        ),
        DebugMultiChoiceRow<PaymentChannel>(
          title: DebugCopy.disabledChannels,
          values: PaymentChannel.values,
          selected: MockSwitches.disabledChannels,
          labelOf: PaymentCopy.channelLabel,
          onToggle: MockSwitches.toggleChannel,
        ),
      ],
    );
  }
}
