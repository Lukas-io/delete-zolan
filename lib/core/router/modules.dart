import 'package:flutter/foundation.dart';
import 'package:zolan/core/router/account_module.dart';
import 'package:zolan/core/router/app_module.dart';
import 'package:zolan/core/router/auth_module.dart';
import 'package:zolan/core/router/business_module.dart';
import 'package:zolan/core/router/debug_module.dart';
import 'package:zolan/core/router/home_module.dart';
import 'package:zolan/core/router/payment_module.dart';
import 'package:zolan/core/router/rates_module.dart';
import 'package:zolan/core/router/shell_module.dart';
import 'package:zolan/core/router/wallet_module.dart';
import 'package:zolan/core/router/zolan_module.dart';

final List<ZolanModule> zolanModules = [
  const AppModule(),
  const AuthModule(),
  const HomeModule(),
  const WalletModule(),
  const RatesModule(),
  const PaymentModule(),
  const AccountModule(),
  const BusinessModule(),
  const ShellModule(),
  if (kDebugMode) const DebugModule(),
];
