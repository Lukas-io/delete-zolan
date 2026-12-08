import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/services/payment/zl_send_source.dart';
import 'package:zolan/core/services/zl_flow_origin.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/core/router/zl_nav.dart';

abstract final class ZlMoneyNav {
  static ZlMoneyGuard get _guard => Get.find<ZlMoneyGuard>();

  static Future<bool> allows(BuildContext context, GuardedAction action, {PaymentChannel? channel}) {
    return _guard.ensure(context, action, channel: channel);
  }

  static Future<void> startSend(BuildContext context, {Currency? currency}) async {
    if (!await allows(context, GuardedAction.send) || !context.mounted) return;
    ZlFlowOrigin.mark(context);
    ZlSendSource.prefer(currency);
    ZlNav.go(context, PaymentRoutes.payment);
  }

  static Future<void> startSendTo(
    BuildContext context, {
    required PaymentChannel channel,
    required String payoutCode,
  }) async {
    if (!await allows(context, GuardedAction.send, channel: channel) || !context.mounted) return;
    ZlFlowOrigin.mark(context);
    ZlSendSource.clear();
    await context.push(PaymentRoutes.recipientDetailsOf(channel.code, payoutCode: payoutCode));
  }

  static Future<void> startAddBeneficiary(BuildContext context) async {
    if (!await allows(context, GuardedAction.addBeneficiary) || !context.mounted) return;
    ZlSendSource.clear();
    await context.push(PaymentRoutes.currencyOf(PaymentChannel.bank.code));
  }

  static Future<void> startConvert(BuildContext context, {Currency? currency}) async {
    if (!await allows(context, GuardedAction.convert) || !context.mounted) return;
    ZlFlowOrigin.mark(context);
    await context.push(WalletRoutes.convertOf(currencyCode: currency?.code));
  }

  static Future<void> startWithdraw(BuildContext context, {required Currency currency}) async {
    if (!await allows(context, GuardedAction.withdraw) || !context.mounted) return;
    ZlFlowOrigin.mark(context);
    await context.push(WalletRoutes.withdrawOf(currency.code));
  }

  static Future<void> startAddMoney(BuildContext context, {Currency? currency}) async {
    if (!await allows(context, GuardedAction.addMoney) || !context.mounted) return;
    await context.push(WalletRoutes.addMoneyOf(currencyCode: currency?.code));
  }

  static Future<bool?> startGetAccount(BuildContext context, Currency currency, {bool replace = false}) async {
    if (!await allows(context, GuardedAction.createAccount) || !context.mounted) return null;
    final route = WalletRoutes.getAccountOf(currency.code);
    if (replace) {
      context.pushReplacement(route);
      return null;
    }
    return context.push<bool>(route);
  }
}
