import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/withdraw_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/core/services/zl_money_auth_flow.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/wallet/withdraw_terms.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/view/wallet/widgets/balance_input_card.dart';
import 'package:zolan/view/wallet/widgets/exchange_input.dart';

class WithdrawAmountScreen extends StatefulWidget {
  const WithdrawAmountScreen({super.key});

  @override
  State<WithdrawAmountScreen> createState() => _WithdrawAmountScreenState();
}

class _WithdrawAmountScreenState extends State<WithdrawAmountScreen> with ZlNoticeListener<WithdrawAmountScreen> {
  final WithdrawController _withdraw = Get.find<WithdrawController>();
  late final ZlMoneyAuthFlow _authFlow = ZlMoneyAuthFlow(
    action: GuardedAction.withdraw,
    title: context.strings.stepUpConvertPinTitle,
    subtitle: context.strings.withdrawPinSubtitle,
  );
  late final ZlRxText _amount = ZlRxText(_withdraw.amountText);

  @override
  void initState() {
    super.initState();
    listenForNotices(_withdraw.notice);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String _arrival(WithdrawTerms? terms) {
    if (terms == null) return '';
    return context.strings.withdrawArrivesValue(terms.minBusinessDays, terms.maxBusinessDays);
  }

  void _changeAccount() => context.pushReplacement(WalletRoutes.withdrawOf(_withdraw.currency.code));

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    // TODO(design) N6: withdraw review step before the PIN
    final outcome = await _authFlow.submit(context, _withdraw.withdraw);
    if (outcome.isFinished && mounted) {
      context.pushReplacement(WalletRoutes.withdrawSuccessOf(_withdraw.currency.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = _withdraw.currency;
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Obx(() {
          final amountError = _withdraw.isInsufficient
              ? context.strings.convertInsufficientBalance
              : _withdraw.amountError;
          final account = _withdraw.selected.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BalanceInputCard(
                balance: context.strings.convertBalanceLine(ZlFormat.symbolAmount(_withdraw.balance)),
                error: amountError,
                input: ExchangeInput(
                  label: context.strings.withdrawAmount,
                  currency: currency,
                  controller: _amount.controller,
                  autofocus: true,
                  hasError: amountError != null,
                  onChanged: _withdraw.setAmountText,
                ),
              ),
              const SizedBox(height: ZlSpace.s4),
              ZlDetailRow(
                label: context.strings.withdrawTo,
                valueWidget: ZlPressable.text(
                  onTap: _changeAccount,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(account?.bankName ?? '', style: context.type.bodyMedium),
                      const SizedBox(width: ZlSpace.s1),
                      ZlIcon(ZlIcons.chevronRight, size: ZlSize.iconField, color: context.colors.inkPlaceholder),
                    ],
                  ),
                ),
              ),
              // TODO(design) N30: withdraw fee, the drawn rows are To and Arrives only
              ZlDetailRow(
                label: context.strings.withdrawArrives,
                value: _arrival(_withdraw.terms.value),
                showsDivider: false,
              ),
            ],
          ).zlEnter(context);
        }),
      ),
      bottom: Obx(
        () => ZlButton(
          label: context.strings.withdrawWithdraw,
          onPressed: _withdraw.canWithdraw ? _submit : null,
          isLoading: _withdraw.isWithdrawing.value,
        ),
      ),
    ).shielded('withdraw_amount');
  }
}
