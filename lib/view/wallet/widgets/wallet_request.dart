import 'package:flutter/widgets.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/view/wallet/widgets/account_created_sheet.dart';

Future<void> requestWallet(BuildContext context, WalletController wallets, Currency currency) async {
  if (!currency.isStablecoin) {
    await ZlMoneyNav.startGetAccount(context, currency);
    return;
  }
  final isAllowed = await ZlMoneyNav.allows(context, GuardedAction.createAccount);
  if (!isAllowed || !context.mounted) return;
  await wallets.createAccount(currency);
  if (context.mounted) {
    await showWalletAccountCreatedSheet(context, body: context.strings.walletAddressCreatedBody(currency.code));
  }
}
