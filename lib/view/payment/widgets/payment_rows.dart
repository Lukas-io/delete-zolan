import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/model/payment/payment_recipient.dart';

class PaymentInfoRow extends StatelessWidget {
  const PaymentInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.isInk = false,
  });

  final String label;
  final String value;
  final bool isInk;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              label,
              style: type.bodyMedium.copyWith(color: c.inkSubtle),
            ),
          ),
          const SizedBox(width: ZlSpace.s4),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: type.bodyMedium.copyWith(
                color: isInk ? c.ink : c.inkSubtle,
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
              Text(
                recipient.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.bodyBold,
              ),
              Text(
                recipient.fullSubtitle,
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

class PaymentRecipientAvatar extends StatelessWidget {
  const PaymentRecipientAvatar({super.key, required this.recipient});

  final PaymentRecipient recipient;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: ZlSize.leading,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ZlAvatar(initials: ZlFormat.initials(recipient.name)),
          Positioned(
            right: -2,
            bottom: -2,
            child: ZlFlag(asset: recipient.payout.flagAsset, size: 14),
          ),
        ],
      ),
    );
  }
}
