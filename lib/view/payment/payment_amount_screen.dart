import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/core/services/zl_deferred_press.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/model/payment/payment_format.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/view/payment/widgets/payment_amount_card.dart';
import 'package:zolan/view/payment/widgets/payment_page.dart';
import 'package:zolan/view/payment/widgets/payment_rows.dart';
import 'package:zolan/view/payment/widgets/payment_sheets.dart';

class PaymentAmountScreen extends StatefulWidget {
  const PaymentAmountScreen({super.key});

  @override
  State<PaymentAmountScreen> createState() => _PaymentAmountScreenState();
}

class _PaymentAmountScreenState extends State<PaymentAmountScreen> with ZlNoticeListener<PaymentAmountScreen> {
  @override
  void initState() {
    super.initState();
    listenForNotices(_payment.notice);
  }

  final PaymentController _payment = Get.find<PaymentController>();
  late final ZlRxText _amount = ZlRxText(_payment.amountText);

  final ZlDeferredPress _continuePress = ZlDeferredPress();

  bool get _isWaitingForEstimate => _payment.isEstimating.value && _payment.amount > 0 && !_payment.isInsufficient;

  void _continue() {
    _continuePress.run(
      isBusy: _payment.isEstimating,
      canProceed: () => mounted && _payment.canContinueAmount,
      proceed: () => context.push(PaymentRoutes.reviewOf(_payment.channel.code)),
    );
  }

  @override
  void dispose() {
    _continuePress.cancel();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickBalance() async {
    final picked = await showBalanceSheet(context, wallets: _payment.wallets);
    if (picked == null) return;
    _payment.chooseSendCurrency(picked);
  }

  @override
  Widget build(BuildContext context) {
    return PaymentPage(
      title: context.strings.paymentAmountTitle,
      bottom: Obx(
        () => ZlButton(
          label: context.strings.commonContinueLabel,
          isLoading: _payment.isEstimating.value,
          acceptsPressWhileLoading: true,
          onPressed: _payment.canContinueAmount || _isWaitingForEstimate ? _continue : null,
        ),
      ),
      children: [
        PaymentRecipientHeader(recipient: _payment.recipient),
        const SizedBox(height: ZlSpace.s6),
        Obx(() {
          final send = _payment.sendCurrency.value;
          return PaymentAmountCard(
            label: context.strings.paymentAmountTitle,
            symbol: send.symbol,
            decimals: send.decimals,
            controller: _amount.controller,
            autofocus: true,
            onChanged: _payment.setAmountText,
            balance: context.strings.convertBalanceLine(
              PaymentFormat.withSymbol(send.symbol, _payment.balance.amount, trimmed: true),
            ),
            error: _payment.isInsufficient ? context.strings.paymentInsufficientBalance : _payment.amountError,
            chip: PaymentCurrencyChip(code: send.code, flagAsset: send.flagAsset, onTap: _pickBalance),
          );
        }),
        const SizedBox(height: ZlSpace.s4),
        Obx(() {
          final send = _payment.sendCurrency.value;
          final payout = _payment.payout;
          final amount = _payment.amount;
          final units = _payment.unitsPerPayout;
          return Column(
            children: [
              PaymentInfoRow(
                isInk: true,
                label: context.strings.paymentTodaysRate,
                value: units == null
                    ? context.strings.paymentNoRate
                    : ZlFormat.rateLine(payout.symbol, send.symbol, units),
              ),
              PaymentInfoRow(
                isInk: true,
                label: context.strings.paymentFees,
                value: ZlFormat.equalsValue(PaymentFormat.withSymbol(send.symbol, _payment.fee.value)),
              ),
              PaymentInfoRow(
                isInk: true,
                label: context.strings.paymentAmountWeSend,
                value: ZlFormat.equalsValue(PaymentFormat.withSymbol(send.symbol, amount)),
              ),
            ],
          );
        }),
        const SizedBox(height: ZlSpace.s4),
        Obx(() {
          final payout = _payment.payout;
          final receive = _payment.receiveAmount;
          return PaymentAmountCard(
            label: _payment.recipient.name,
            symbol: payout.symbol,
            value: _payment.amount > 0 && _payment.preview.value != null ? PaymentFormat.compact(receive) : null,
            chip: PaymentCurrencyChip(code: payout.code, flagAsset: payout.flagAsset),
          );
        }),
        const SizedBox(height: ZlSpace.s4),
      ],
    );
  }
}
