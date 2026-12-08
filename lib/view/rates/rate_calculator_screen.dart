import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/rates/rates_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_option_sheet.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/model/rates/rate_currency.dart';
import 'package:zolan/model/rates/rate_payout_option.dart';
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/view/rates/widgets/rate_amount_card.dart';
import 'package:zolan/view/rates/widgets/rate_currency_sheet.dart';
import 'package:zolan/view/rates/widgets/rate_waitlist_view.dart';

class RateCalculatorScreen extends StatefulWidget {
  const RateCalculatorScreen({super.key, required this.currencyCode});

  final String currencyCode;

  @override
  State<RateCalculatorScreen> createState() => _RateCalculatorScreenState();
}

class _RateCalculatorScreenState extends State<RateCalculatorScreen> {
  final RatesController _rates = Get.find<RatesController>();
  late final ZlRxText _pay = ZlRxText(_rates.payText);
  late final ZlRxText _receive = ZlRxText(_rates.receiveText);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _rates.openCalculator(widget.currencyCode));
  }

  @override
  void dispose() {
    _pay.dispose();
    _receive.dispose();
    super.dispose();
  }

  Future<void> _pickReceive() async {
    final picked = await showRateCurrencySheet(context);
    if (picked != null) _rates.selectReceive(picked);
  }

  Future<void> _pickPayout() async {
    final picked = await showZlOptionSheet<RatePayoutOption>(
      context,
      title: context.strings.ratesPayout,
      options: _rates.payoutOptions.toList(),
      labelOf: (option) => option.label,
      selected: _rates.payout.value,
    );
    if (picked == null) return;
    ZlHaptics.selectionChanged();
    _rates.selectPayout(picked);
  }

  void _send() {
    final receive = _rates.receive.value;
    final payout = _rates.payout.value;
    if (receive == null || payout == null) return;
    ZlMoneyNav.startSendTo(context, channel: payout.channel, payoutCode: receive.code);
  }

  @override
  Widget build(BuildContext context) {
    return ZlCaptureShield(
      child: Obx(() {
        final pay = _rates.pay.value;
        final receive = _rates.receive.value;
        if (pay == null || receive == null) return const ZlScaffold(appBar: ZlAppBar(), body: ZlContentSpinner());
        return ZlScaffold(
          appBar: ZlAppBar(title: context.strings.ratesPair(pay.code, receive.code)),
          body: _rates.isComingSoon ? RateWaitlistView(currency: receive) : _calculator(pay, receive),
          bottom: _rates.isComingSoon ? _waitlistButton() : _sendButton(),
        );
      }),
    );
  }

  Widget _calculator(RateCurrency pay, RateCurrency receive) {
    final rate = _rates.rate.value;
    final rateText = rate == null
        ? null
        : context.strings.ratesRateLine(receive.symbol, pay.symbol, ZlFormat.rate(rate.rate));
    final fee = '=${pay.symbol}${ZlFormat.amount(_rates.fee)}';
    final send = '=${pay.symbol}${ZlFormat.amount(_rates.amountWeSend)}';
    // TODO(design) N50: rate loading and error state, and the pay currency picker (the chip is drawn with a chevron)
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rateText != null) _RateBadge(text: rateText),
          const SizedBox(height: ZlSpace.s5),
          RateAmountCard(
            label: context.strings.ratesRecipientsGet,
            currency: receive,
            controller: _receive.controller,
            onChanged: _rates.setReceiveText,
            onPickCurrency: _pickReceive,
          ),
          const SizedBox(height: ZlSpace.s4),
          RateAmountCard(
            label: context.strings.ratesYouPay,
            currency: pay,
            controller: _pay.controller,
            onChanged: _rates.setPayText,
          ),
          const SizedBox(height: ZlSpace.s5),
          // TODO(design) N49: Payout select options are not drawn, a sheet of the mock options stands in
          ZlSelectField(
            label: context.strings.ratesPayout,
            placeholder: context.strings.ratesPayoutPlaceholder,
            value: _rates.payout.value?.label,
            onTap: _pickPayout,
          ),
          const SizedBox(height: ZlSpace.s5),
          _SummaryRow(label: context.strings.ratesTodaysRate, value: rateText ?? ''),
          _SummaryRow(label: context.strings.ratesFees, value: fee),
          _SummaryRow(label: context.strings.ratesAmountWeSend, value: send),
        ],
      ).zlEnter(context),
    );
  }

  Widget _sendButton() {
    return Obx(() => ZlButton(label: context.strings.ratesSendMoney, onPressed: _rates.canSend ? _send : null));
  }

  Widget _waitlistButton() {
    return Obx(() {
      final joined = _rates.hasJoined.value;
      return ZlSwap(
        value: joined,
        scaleFrom: 0.96,
        child: ZlButton(
          label: joined ? context.strings.ratesWaitlistJoined : context.strings.ratesWaitlistButton,
          variant: joined ? ZlButtonVariant.gray : ZlButtonVariant.primary,
          leading: joined ? ZlIcons.check : null,
          onPressed: joined ? null : _rates.joinWaitlist,
          isLoading: _rates.isJoining.value,
        ),
      );
    });
  }
}

class _RateBadge extends StatelessWidget {
  const _RateBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: ZlSpace.s1),
        decoration: ShapeDecoration(
          color: c.brandSoft,
          shape: StadiumBorder(side: BorderSide(color: c.brand)),
        ),
        child: ZlRoll(text: text, style: context.type.bodyMedium),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: context.type.bodyMedium.copyWith(color: context.colors.inkSubtle)),
          ),
          const SizedBox(width: ZlSpace.s3),
          Flexible(
            child: ZlRoll(text: value, style: context.type.bodyMedium),
          ),
        ],
      ),
    );
  }
}
