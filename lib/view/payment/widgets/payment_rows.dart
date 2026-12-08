import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_recipient_labels.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/model/payment/payment_recipient.dart';

class PaymentInfoRow extends StatelessWidget {
  const PaymentInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.isInk = false,
    this.verticalPadding = ZlSpace.s2,
  });

  final String label;
  final String value;
  final bool isInk;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(label, style: type.bodyMedium.copyWith(color: c.inkSubtle)),
          ),
          const SizedBox(width: ZlSpace.s4),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: ZlRoll(
                text: value,
                style: type.bodyMedium.copyWith(color: isInk ? c.ink : c.inkSubtle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentRecipientHeader extends StatelessWidget {
  const PaymentRecipientHeader({super.key, required this.recipient});

  final PaymentRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        ZlAvatar(initials: ZlFormat.initials(recipient.name)),
        const SizedBox(width: ZlSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(recipient.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
              Text(
                context.strings.recipientFullSubtitle(recipient),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.bodyMedium.copyWith(color: c.inkSubtle),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
