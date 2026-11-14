import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/copy/payment_safety_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_divider.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_server_notice.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_format.dart';
import 'package:zolan/model/payment/payment_preview.dart';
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

  bool _isOpeningPin = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _openPin() async {
    if (_isOpeningPin) return;
    _isOpeningPin = true;
    try {
      await context.push(PaymentRoutes.pinOf(widget.channel.code));
    } finally {
      _isOpeningPin = false;
    }
  }

  List<Widget> _recipientRows(PaymentRecipient recipient, PaymentPreview? held) {
    final name = held?.payeeName ?? recipient.name;
    final rows = widget.channel == PaymentChannel.bank
        ? [
            (PaymentCopy.accountName, name),
            (PaymentCopy.bankName, recipient.bankName ?? ''),
            (PaymentCopy.accountNumber, recipient.identifier),
          ]
        : [
            (PaymentCopy.accountName, name),
            (
              PaymentCopy.paymentMethod,
              PaymentCopy.reviewMethod(widget.channel),
            ),
            (PaymentCopy.reviewIdLabel(widget.channel), recipient.identifier),
          ];
    return [
      for (final row in rows)
        PaymentInfoRow(
          label: row.$1,
          value: row.$2,
          isInk: true,
          verticalPadding: ZlSpace.s3,
        ),
    ];
  }

  List<Widget> _notices(PaymentPreview? held) {
    if (held == null) return const [];
    return [
      if (!held.isPayeeMatch) ...[
        const ZlServerNotice(
          title: PaymentSafetyCopy.payeeMismatchTitle,
          message: PaymentSafetyCopy.payeeMismatchBody,
          isBlocking: true,
        ),
        const SizedBox(height: ZlSpace.s3),
      ],
      for (final notice in held.notices) ...[
        ZlServerNotice.fromServer(notice),
        const SizedBox(height: ZlSpace.s3),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final held = _payment.preview.value;
      final canSend = held != null && !held.isBlocked && !_payment.isSubmitting.value;
      return PaymentPage(
        title: PaymentCopy.reviewTitle,
        bottom: ZlButton(label: PaymentCopy.send, onPressed: canSend ? _openPin : null),
        children: [
          ..._notices(held),
          ..._recipientRows(_payment.recipient, held),
          const SizedBox(height: ZlSpace.s4),
          const ZlDivider(),
          const SizedBox(height: ZlSpace.s4),
          ..._amountRows(held),
          const SizedBox(height: ZlSpace.s4),
          ZlTextField(
            label: PaymentCopy.descriptionLabel,
            placeholder: PaymentCopy.descriptionPlaceholder,
            controller: _description,
            sensitivity: ZlFieldSensitivity.free,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: _payment.setDescription,
          ),
        ],
      );
    });
  }

  List<Widget> _amountRows(PaymentPreview? held) {
    final recipient = _payment.recipient;
    final send = held?.amount.currency.symbol ?? _payment.sendCurrency.value.symbol;
    final payout = held?.payout.symbol ?? _payment.payout.value.symbol;
    return [
      PaymentInfoRow(
        label: PaymentCopy.amountToSend,
        value: PaymentFormat.withSymbol(send, held?.amount.amount ?? _payment.amount, trimmed: true),
        isInk: true,
        verticalPadding: ZlSpace.s3,
      ),
      PaymentInfoRow(
        label: PaymentCopy.fees,
        value: PaymentFormat.withSymbol(send, held?.fee.amount ?? _payment.fee.value, trimmed: true),
        isInk: true,
        verticalPadding: ZlSpace.s3,
      ),
      PaymentInfoRow(
        label: PaymentCopy.recipientGets(held?.payeeName ?? recipient.name),
        value: PaymentFormat.withSymbol(payout, held?.receive ?? _payment.receiveAmount, trimmed: true),
        isInk: true,
        verticalPadding: ZlSpace.s3,
      ),
    ];
  }
}
