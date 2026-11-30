import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/convert_controller.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/core/security/zl_pin_policy.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_pickers.dart';
import 'package:zolan/design/widgets/zl_pin_sheet.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/wallet/widgets/exchange_input.dart';

class ConvertScreen extends StatefulWidget {
  const ConvertScreen({super.key, this.currency = Currency.ngn});

  final Currency currency;

  @override
  State<ConvertScreen> createState() => _ConvertScreenState();
}

class _ConvertScreenState extends State<ConvertScreen> with ZlNoticeListener<ConvertScreen> {
  final ConvertController _convert = Get.find<ConvertController>();
  final ZlPinPolicy _pinPolicy = Get.find<ZlPinPolicy>();
  final TextEditingController _amount = TextEditingController();

  @override
  void initState() {
    super.initState();
    listenForNotices(_convert.notice);
    _convert.prepare(widget.currency);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickFrom() async {
    final picked = await showZlCurrencySheet(context, selected: _convert.from.value);
    if (picked != null) _convert.setFrom(picked);
  }

  Future<void> _pickTo() async {
    final picked = await showZlCurrencySheet(context, selected: _convert.to.value);
    if (picked != null) _convert.setTo(picked);
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    // TODO(design): N5 convert review step before the PIN
    var outcome = _pinPolicy.requires(GuardedAction.convert) ? await _confirmWithPin() : await _convert.convert();
    if (outcome == ConvertOutcome.needsStepUp && mounted) outcome = await _confirmWithPin();
    final isFinished = outcome == ConvertOutcome.done || outcome == ConvertOutcome.processing;
    if (isFinished && mounted) context.pushReplacement(WalletRoutes.convertSuccess);
  }

  Future<ConvertOutcome> _confirmWithPin() async {
    final confirmed = await ZlStepUp.authorise<ConvertOutcome>(
      context,
      title: StepUpCopy.convertPinTitle,
      subtitle: StepUpCopy.convertPinSubtitle,
      attempt: (auth) async {
        final next = await _convert.convert(auth: auth);
        return switch (next) {
          ConvertOutcome.done || ConvertOutcome.processing => ZlPinSheetResult.done(next),
          ConvertOutcome.wrongPin => const ZlPinSheetResult.retry(StepUpCopy.pinIncorrect),
          ConvertOutcome.needsStepUp => const ZlPinSheetResult.retry(StepUpCopy.stepUpAgain),
          ConvertOutcome.failed => const ZlPinSheetResult.cancel(),
        };
      },
    );
    return confirmed ?? ConvertOutcome.failed;
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Obx(() {
          final from = _convert.from.value;
          final to = _convert.to.value;
          final quote = _convert.quote.value;
          final hasQuote = _convert.hasQuote;
          final isInsufficient = _convert.isInsufficient;
          final fee = hasQuote ? quote!.fee.amount : 0.0;
          final send = hasQuote ? quote!.from.amount - quote.fee.amount : 0.0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BalanceInput(
                balance: WalletCopy.balanceLine(ZlFormat.symbolAmount(_convert.balance)),
                error: isInsufficient ? WalletCopy.insufficientBalance : null,
                input: ExchangeInput(
                  label: WalletCopy.amountToConvert,
                  currency: from,
                  controller: _amount,
                  autofocus: true,
                  hasError: isInsufficient,
                  onChanged: _convert.setAmountText,
                  onCurrencyTap: _pickFrom,
                ),
              ),
              const SizedBox(height: ZlSpace.s4),
              _RateRow(
                label: WalletCopy.todaysRate,
                // TODO(api): show the rate from the quote, not usdPerUnit
                value: ZlFormat.inverseRate(from, to, from.usdPerUnit / to.usdPerUnit),
              ),
              _RateRow(label: WalletCopy.fees, value: '=${from.symbol}${ZlFormat.amount(fee)}'),
              _RateRow(label: WalletCopy.amountWeSend, value: '=${from.symbol}${ZlFormat.amount(send)}'),
              const SizedBox(height: ZlSpace.s4),
              ExchangeInput(
                label: WalletCopy.amountToReceive,
                currency: to,
                displayValue: hasQuote ? ZlFormat.wholeOrFraction(quote!.to.amount) : null,
                onCurrencyTap: _pickTo,
              ),
            ],
          ).zlEnter(context);
        }),
      ),
      bottom: Obx(
        () => ZlButton(
          label: WalletCopy.convert,
          onPressed: _convert.canConvert && !_convert.isQuoting.value ? _submit : null,
          isLoading: _convert.isConverting.value || _convert.isQuoting.value,
        ),
      ),
    );
  }
}

class _BalanceInput extends StatelessWidget {
  const _BalanceInput({required this.balance, required this.input, this.error});

  final String balance;
  final Widget input;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(ZlRadius.card)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: ZlSpace.s1),
                child: Text(balance, textAlign: TextAlign.center, style: context.type.bodyMedium),
              ),
              input,
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: ZlSpace.s1),
          Text(error!, style: context.type.small.copyWith(color: c.danger)),
        ],
      ],
    );
  }
}

class _RateRow extends StatelessWidget {
  const _RateRow({required this.label, required this.value});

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
          Text(value, textAlign: TextAlign.right, style: context.type.bodyMedium),
        ],
      ),
    );
  }
}
