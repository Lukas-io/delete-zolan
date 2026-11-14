import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/rates/rates_controller.dart';
import 'package:zolan/core/copy/rates_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pickers.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/rates/widgets/rate_amount_card.dart';
import 'package:zolan/view/rates/widgets/rate_row.dart';

class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key});

  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  static const double _listMinHeight = 200;

  final RatesController _rates = Get.find<RatesController>();
  late final TextEditingController _amount = TextEditingController(text: RatesController.defaultAmount.toStringAsFixed(0));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _rates.load());
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickFrom() async {
    final picked = await showZlCurrencySheet(context, selected: _rates.from.value);
    if (picked != null) _rates.setFrom(picked);
  }

  Future<void> _pickTo() async {
    final picked = await showZlCurrencySheet(context, selected: _rates.to.value);
    if (picked != null) _rates.setTo(picked);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(ZlSpace.s4),
            child: Semantics(header: true, child: Text(RatesCopy.title, style: context.type.h4)),
          ),
          Expanded(
            child: ZlPullRefresh(
              onRefresh: _rates.reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s4, ZlSpace.gutter, ZlSpace.s6),
                children: [
                  _converter().zlEnter(context),
                  const SizedBox(height: ZlSpace.s8),
                  _filters().zlEnter(context, index: 1),
                  const SizedBox(height: ZlSpace.group),
                  _rateList().zlEnter(context, index: 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _converter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Obx(
          () => RateAmountCard(
            currency: _rates.from.value,
            controller: _amount,
            onChanged: _rates.setAmount,
            onPickCurrency: _pickFrom,
          ),
        ),
        const SizedBox(height: ZlSpace.s4),
        Obx(
          () => RateAmountCard(
            currency: _rates.to.value,
            readOnlyText: '${_rates.to.value.symbol}${ZlFormat.amount(_rates.converted)}',
            onPickCurrency: _pickTo,
          ),
        ),
        const SizedBox(height: ZlSpace.s6),
        ZlButton(label: RatesCopy.send, onPressed: () => context.go(PaymentRoutes.payment)),
      ],
    );
  }

  Widget _filters() {
    return SizedBox(
      height: ZlSize.chip,
      child: Obx(() {
        final selected = _rates.filter.value;
        final options = _rates.filterOptions;
        return ListView(
          scrollDirection: Axis.horizontal,
          children: [
            ZlChip(
              label: RatesCopy.all,
              style: selected == null ? ZlChipStyle.active : ZlChipStyle.outlined,
              onTap: () => _rates.pickFilter(null),
            ),
            for (final currency in options) ...[
              const SizedBox(width: ZlSpace.s2h),
              _currencyChip(currency, isSelected: selected == currency),
            ],
          ],
        );
      }),
    );
  }

  Widget _currencyChip(Currency currency, {required bool isSelected}) {
    return ZlChip(
      label: currency.code,
      leading: ZlFlag.currency(currency),
      style: isSelected ? ZlChipStyle.active : ZlChipStyle.outlined,
      onTap: () => _rates.pickFilter(currency),
    );
  }

  Widget _rateList() {
    return Obx(() {
      final state = _rates.state.value;
      final rates = _rates.visibleRates;
      final phase = rates.isNotEmpty ? LoadState.loaded : state;
      return ZlHandoff(
        value: (phase, _rates.from.value),
        sizesToActive: true,
        child: switch (phase) {
          LoadState.loaded => Column(
            children: [
              for (var i = 0; i < rates.length; i++) ...[
                if (i > 0) const SizedBox(height: ZlSpace.s4),
                RateRow(rate: rates[i], onTap: () => _rates.setTo(rates[i].to)),
              ],
            ],
          ),
          LoadState.failed => ZlStateCard(onAction: _rates.reload),
          _ => const SizedBox(height: _listMinHeight, child: ZlContentSpinner()),
        },
      );
    });
  }
}
