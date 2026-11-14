import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_divider.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_format.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/view/payment/widgets/payment_page.dart';
import 'package:zolan/view/payment/widgets/payment_rows.dart';

class PaymentReviewScreen extends StatefulWidget {
  const PaymentReviewScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  State<PaymentReviewScreen> createState() => _PaymentReviewScreenState();
}

class _PaymentReviewScreenState extends State<PaymentReviewScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  late final TextEditingController _description = TextEditingController(
    text: _payment.description.value,
  );

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  List<Widget> _recipientRows(PaymentRecipient recipient) {
    final rows = widget.channel == PaymentChannel.bank
        ? [
            (PaymentCopy.accountName, recipient.name),
            (PaymentCopy.bankName, recipient.bankName ?? ''),
            (PaymentCopy.accountNumber, recipient.identifier),
          ]
        : [
            (PaymentCopy.accountName, recipient.name),
            (
              PaymentCopy.paymentMethod,
              PaymentCopy.reviewMethod(widget.channel),
            ),
            (PaymentCopy.reviewIdLabel(widget.channel), recipient.identifier),
          ];
    return [
      for (final row in rows)
        PaymentInfoRow(label: row.$1, value: row.$2, isInk: true),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final recipient = _payment.recipient;
    final send = _payment.sendCurrency.value;
    final payout = _payment.payout.value;
    return PaymentPage(
      title: PaymentCopy.reviewTitle,
      bottom: ZlButton(
        label: PaymentCopy.send,
        onPressed: () => context.push(PaymentRoutes.pinOf(widget.channel.code)),
      ),
      children: [
        ..._recipientRows(recipient),
        const SizedBox(height: ZlSpace.s2),
        const ZlDivider(),
        const SizedBox(height: ZlSpace.s2),
        PaymentInfoRow(
          label: PaymentCopy.amountToSend,
          value: PaymentFormat.withSymbol(
            send.symbol,
            _payment.amount,
            trimmed: true,
          ),
          isInk: true,
        ),
        PaymentInfoRow(
          label: PaymentCopy.fees,
          value: PaymentFormat.withSymbol(
            send.symbol,
            _payment.fee.value,
            trimmed: true,
          ),
          isInk: true,
        ),
        PaymentInfoRow(
          label: PaymentCopy.recipientGets(recipient.name),
          value: PaymentFormat.withSymbol(
            payout.symbol,
            _payment.receiveAmount,
            trimmed: true,
          ),
          isInk: true,
        ),
        const SizedBox(height: ZlSpace.s4),
        ZlTextField(
          label: PaymentCopy.descriptionLabel,
          placeholder: PaymentCopy.descriptionPlaceholder,
          controller: _description,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: _payment.setDescription,
        ),
      ],
    );
  }
}
