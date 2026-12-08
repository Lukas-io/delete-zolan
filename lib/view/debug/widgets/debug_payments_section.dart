import 'package:flutter/material.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/view/debug/widgets/debug_rows.dart';

class DebugPaymentsSection extends StatelessWidget {
  const DebugPaymentsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DebugSectionHeader(context.strings.debugSectionPayments),
        DebugChoiceRow<MockSendOutcome>(
          title: context.strings.debugSendOutcome,
          values: MockSendOutcome.values,
          selected: MockSwitches.sendOutcome,
          labelOf: (value) => context.strings.debugLabel(value.name),
        ),
        DebugChoiceRow<MockPayeeName>(
          title: context.strings.debugPayeeName,
          values: MockPayeeName.values,
          selected: MockSwitches.payeeName,
          labelOf: (value) => context.strings.debugLabel(value.name),
        ),
        DebugMultiChoiceRow<PaymentChannel>(
          title: context.strings.debugDisabledChannels,
          values: PaymentChannel.values,
          selected: MockSwitches.disabledChannels,
          labelOf: (channel) => context.strings.paymentChannelLabel(channel.name),
          onToggle: MockSwitches.toggleChannel,
        ),
      ],
    );
  }
}
