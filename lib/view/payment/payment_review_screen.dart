import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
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
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/view/payment/widgets/payment_page.dart';
import 'package:zolan/view/payment/widgets/payment_rows.dart';

class PaymentReviewScreen extends StatefulWidget {
  const PaymentReviewScreen({super.key});

  @override
  State<PaymentReviewScreen> createState() => _PaymentReviewScreenState();
}

class _PaymentReviewScreenState extends State<PaymentReviewScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  late final ZlRxText _description = ZlRxText(_payment.description);

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _openPin() => context.push<Object?>(PaymentRoutes.pinOf(_payment.channel.code));

  List<Widget> _recipientRows(PaymentRecipient recipient, PaymentPreview? held) {
    final name = held?.payeeName ?? recipient.name;
    final rows = _payment.channel == PaymentChannel.bank
        ? [
            (context.strings.paymentAccountName, name),
            (context.strings.paymentBankName, recipient.bankName ?? ''),
            (context.strings.paymentAccountNumber, recipient.identifier),
          ]
        : [
            (context.strings.paymentAccountName, name),
            (context.strings.paymentPaymentMethod, context.strings.paymentReviewMethod(_payment.channel.name)),
            (context.strings.paymentReviewIdLabel(_payment.channel.name), recipient.identifier),
          ];
    return [
      for (final row in rows) PaymentInfoRow(label: row.$1, value: row.$2, isInk: true, verticalPadding: ZlSpace.s3),
    ];
  }

  List<Widget> _notices(PaymentPreview? held) {
    if (held == null) return const [];
    return [
      if (!held.isPayeeMatch) ...[
        ZlServerNotice(
          title: context.strings.paymentSafetyPayeeMismatchTitle,
          message: context.strings.paymentSafetyPayeeMismatchBody,
          isBlocking: true,
        ),
        const SizedBox(height: ZlSpace.s3),
      ],
      for (final notice in held.notices) ...[
        ZlServerNotice(
          title: context.strings.paymentSafetyNoticeTitle(notice.kind.name),
          message: notice.message,
          isBlocking: notice.isBlocking,
        ),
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
        title: context.strings.paymentReviewTitle,
        bottom: ZlButton(label: context.strings.paymentSend, onPressed: canSend ? _openPin : null),
        children: [
          ..._notices(held),
          ..._recipientRows(_payment.recipient, held),
          const SizedBox(height: ZlSpace.s4),
          const ZlDivider(),
          const SizedBox(height: ZlSpace.s4),
          ..._amountRows(held),
          const SizedBox(height: ZlSpace.s4),
          ZlTextField(
            label: context.strings.paymentDescriptionLabel,
            placeholder: context.strings.paymentDescriptionPlaceholder,
            controller: _description.controller,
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
    final payout = held?.payout.symbol ?? _payment.payout.symbol;
    return [
      PaymentInfoRow(
        label: context.strings.paymentAmountToSend,
        value: PaymentFormat.withSymbol(send, held?.amount.amount ?? _payment.amount, trimmed: true),
        isInk: true,
        verticalPadding: ZlSpace.s3,
      ),
      PaymentInfoRow(
        label: context.strings.paymentFees,
        value: PaymentFormat.withSymbol(send, held?.fee.amount ?? _payment.fee.value, trimmed: true),
        isInk: true,
        verticalPadding: ZlSpace.s3,
      ),
      PaymentInfoRow(
        label: context.strings.paymentRecipientGets(held?.payeeName ?? recipient.name),
        value: PaymentFormat.withSymbol(payout, held?.receive ?? _payment.receiveAmount, trimmed: true),
        isInk: true,
        verticalPadding: ZlSpace.s3,
      ),
    ];
  }
}
