import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/core/services/zl_deferred_press.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_format.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/payment/widgets/payment_amount_card.dart';
import 'package:zolan/view/payment/widgets/payment_page.dart';
import 'package:zolan/view/payment/widgets/payment_rows.dart';
import 'package:zolan/view/payment/widgets/payment_sheets.dart';

class PaymentAmountScreen extends StatefulWidget {
  const PaymentAmountScreen({super.key, required this.channel});

  final PaymentChannel channel;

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
  late final TextEditingController _amount = TextEditingController(text: _payment.amountText.value);

  final ZlDeferredPress _continuePress = ZlDeferredPress();

  bool get _isWaitingForEstimate => _payment.isEstimating.value && _payment.amount > 0 && !_payment.isInsufficient;

  void _continue() {
    _continuePress.run(
      isBusy: _payment.isEstimating,
      canProceed: () => mounted && _payment.canContinueAmount,
      proceed: () => context.push(PaymentRoutes.reviewOf(widget.channel.code)),
    );
  }

  @override
  void dispose() {
    _continuePress.cancel();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickBalance() async {
    final picked = await showBalanceSheet(context, wallets: _payment.wallets, selected: _payment.sendCurrency.value);
    if (picked == null) return;
    _payment.chooseSendCurrency(picked);
    _amount.clear();
  }

  @override
  Widget build(BuildContext context) {
    return PaymentPage(
      title: PaymentCopy.amountTitle,
      bottom: Obx(
        () => ZlButton(
          label: Copy.continueLabel,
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
            label: PaymentCopy.amountTitle,
            symbol: send.symbol,
            decimals: send.decimals,
            controller: _amount,
            autofocus: true,
            onChanged: _payment.setAmountText,
            balance: PaymentCopy.balance(PaymentFormat.withSymbol(send.symbol, _payment.balance.amount, trimmed: true)),
            error: _payment.isInsufficient ? PaymentCopy.insufficientBalance : null,
            chip: PaymentCurrencyChip(code: send.code, flagAsset: send.flagAsset, onTap: _pickBalance),
          );
        }),
        const SizedBox(height: ZlSpace.s4),
        Obx(() {
          final send = _payment.sendCurrency.value;
          final payout = _payment.payout.value;
          final amount = _payment.amount;
          final units = _payment.unitsPerPayout;
          return Column(
            children: [
              PaymentInfoRow(
                isInk: true,
                label: PaymentCopy.todaysRate,
                value: units == null
                    ? PaymentCopy.noRate
                    : '${payout.symbol}1 = ${PaymentFormat.withSymbol(send.symbol, units, trimmed: true)}',
              ),
              PaymentInfoRow(
                isInk: true,
                label: PaymentCopy.fees,
                value: '=${PaymentFormat.withSymbol(send.symbol, _payment.fee.value)}',
              ),
              PaymentInfoRow(
                isInk: true,
                label: PaymentCopy.amountWeSend,
                value: '=${PaymentFormat.withSymbol(send.symbol, amount)}',
              ),
            ],
          );
        }),
        const SizedBox(height: ZlSpace.s4),
        Obx(() {
          final payout = _payment.payout.value;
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
