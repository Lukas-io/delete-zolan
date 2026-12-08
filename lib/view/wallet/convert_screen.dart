import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/convert_controller.dart';
import 'package:zolan/core/copy/convert_copy.dart';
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
import 'package:zolan/design/widgets/zl_pin_sheet.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/view/wallet/widgets/balance_input_card.dart';
import 'package:zolan/view/wallet/widgets/exchange_input.dart';
import 'package:zolan/design/widgets/zl_option_sheet.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/model/common/currency.dart';

class ConvertScreen extends StatefulWidget {
  const ConvertScreen({super.key});

  @override
  State<ConvertScreen> createState() => _ConvertScreenState();
}

class _ConvertScreenState extends State<ConvertScreen> with ZlNoticeListener<ConvertScreen> {
  final ConvertController _convert = Get.find<ConvertController>();
  final ZlPinPolicy _pinPolicy = Get.find<ZlPinPolicy>();
  late final ZlRxText _amount = ZlRxText(_convert.amountText);

  @override
  void initState() {
    super.initState();
    listenForNotices(_convert.notice);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<Currency?> _pickCurrency(Currency selected) {
    return showZlOptionSheet<Currency>(
      context,
      title: Copy.selectCurrency,
      options: Currency.values,
      labelOf: (currency) => '${currency.code} · ${currency.name}',
      selected: selected,
      leadingOf: (currency) => ZlFlag.currency(currency, size: ZlSize.flagRow),
    );
  }

  Future<void> _pickFrom() async {
    final picked = await _pickCurrency(_convert.from.value);
    if (picked != null) _convert.setFrom(picked);
  }

  Future<void> _pickTo() async {
    final picked = await _pickCurrency(_convert.to.value);
    if (picked != null) _convert.setTo(picked);
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    // TODO(design) N5: convert review step before the PIN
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
          final fee = hasQuote ? quote!.feeAmount.amount : 0.0;
          final send = hasQuote ? quote!.netFromAmount.amount : 0.0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BalanceInputCard(
                balance: ConvertCopy.balanceLine(ZlFormat.symbolAmount(_convert.balance)),
                error: isInsufficient ? ConvertCopy.insufficientBalance : null,
                input: ExchangeInput(
                  label: ConvertCopy.amountToConvert,
                  currency: from,
                  controller: _amount.controller,
                  autofocus: true,
                  hasError: isInsufficient,
                  onChanged: _convert.setAmountText,
                  onCurrencyTap: _pickFrom,
                ),
              ),
              const SizedBox(height: ZlSpace.s4),
              _RateRow(
                label: ConvertCopy.todaysRate,
                value: hasQuote ? ZlFormat.inverseRate(from, to, quote!.rate) : ConvertCopy.noRate,
              ),
              _RateRow(label: ConvertCopy.fees, value: '=${from.symbol}${ZlFormat.amount(fee)}'),
              _RateRow(label: ConvertCopy.amountWeSend, value: '=${from.symbol}${ZlFormat.amount(send)}'),
              const SizedBox(height: ZlSpace.s4),
              ExchangeInput(
                label: ConvertCopy.amountToReceive,
                currency: to,
                displayValue: hasQuote ? ZlFormat.wholeOrFraction(quote!.toAmount.amount) : null,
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
