import 'dart:async';

import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/payment/payment_preview.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/account_terms.dart';
import 'package:zolan/model/wallet/bank_account.dart';
import 'package:zolan/model/wallet/deposit_info.dart';
import 'package:zolan/model/wallet/quote.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/model/wallet/withdraw_terms.dart';

abstract interface class WalletRepository {
  Stream<void> get changes;

  Future<List<Currency>> getCurrencies();

  Future<List<Wallet>> getWallets();

  Future<Wallet> getWallet(Currency currency);

  Future<Money> getTotalBalanceUsd();

  Future<Wallet> requestAccount(Currency currency, {bool consent = false, CryptoNetwork? network, String? type});

  Future<Map<Currency, AccountTerms>> getAccountTerms();

  Future<DepositInfo> getDepositInfo(Currency currency, {CryptoNetwork? network});

  Future<bool> isFirstDepositFree();

  Future<WithdrawTerms> getWithdrawTerms(Currency currency, {Money? amount});

  Future<TransactionRecord?> checkForDeposit(Currency currency);

  Future<ConversionQuote> getQuote({required Money amount, required Currency to});

  Future<PaymentPreview> preview({required PaymentRecipient recipient, required Money amount});

  Future<TransactionRecord> send({
    required String previewId,
    required TransactionAuth auth,
    required String idempotencyKey,
    String? note,
  });

  Future<TransactionRecord?> transferByKey(String idempotencyKey);

  Future<TransactionRecord> convert({required String quoteId, required String idempotencyKey, TransactionAuth? auth});

  Future<TransactionRecord> withdraw({
    required Money amount,
    required BankAccount account,
    required String idempotencyKey,
    TransactionAuth? auth,
  });
}
