import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_directory.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/payment/payment_result.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

class PaymentService {
  PaymentService(this._wallets, this._users, this._session);

  final WalletRepository _wallets;
  final UserRepository _users;
  final SessionRepository _session;
  final Map<String, TransactionRecord> _settled = {};

  Future<List<Beneficiary>> recipients(PaymentChannel channel) =>
      _users.getBeneficiaries(channel: channel);

  Future<void> removeRecipient(String id) => _users.deleteBeneficiary(id);

  Future<List<Wallet>> sendableWallets() async {
    final wallets = await _wallets.getWallets();
    return [
      for (final wallet in wallets)
        if (wallet.currency.isFiat) wallet,
    ];
  }

  Future<double> estimateFee({
    required PaymentChannel channel,
    required double amount,
    required Currency currency,
  }) {
    return _wallets.estimateFee(
      channel: channel,
      amount: amount,
      currency: currency,
    );
  }

  Future<String> lookupAccountName({
    required PayoutCurrency payout,
    required String accountNumber,
  }) async {
    await MockLatency.wait();
    return PaymentDirectory.holderFor('${payout.code}$accountNumber');
  }

  Future<({String id, String name})> readQrCode() async {
    await MockLatency.wait();
    return (
      id: PaymentDirectory.mockQrId,
      name: PaymentDirectory.holderFor(PaymentDirectory.mockQrId),
    );
  }

  Future<PaymentResult> submit({
    required String attemptKey,
    required String pin,
    required PaymentRecipient recipient,
    required double amount,
    required Currency currency,
    required bool savesRecipient,
    String? note,
  }) async {
    final existing = _settled[attemptKey];
    if (existing != null) return PaymentResult.approved(existing);
    final isPinValid = await _session.verifyPin(pin);
    if (!isPinValid) return const PaymentResult.wrongPin();
    try {
      final record = await _wallets.send(
        beneficiary: recipient.beneficiary,
        channel: recipient.channel,
        recipientName: recipient.name,
        recipientDetail: recipient.fullSubtitle,
        amount: amount,
        currency: currency,
        note: note,
      );
      _settled[attemptKey] = record;
      if (savesRecipient && recipient.beneficiary == null) {
        await _save(recipient);
      }
      return PaymentResult.approved(record);
    } on ZlApiException catch (error) {
      return PaymentResult.failed(error.message);
    }
  }

  Future<void> _save(PaymentRecipient recipient) async {
    final channel = recipient.channel;
    final beneficiary = Beneficiary(
      id: '',
      name: recipient.name,
      channel: channel,
      currency: recipient.payout.walletEquivalent,
      country: recipient.payout.country,
      createdAt: DateTime.now(),
      bankName: recipient.bankName,
      accountNumber: channel == PaymentChannel.bank
          ? recipient.identifier
          : null,
      alipayId: channel == PaymentChannel.alipay ? recipient.identifier : null,
      wechatId: channel == PaymentChannel.wechat ? recipient.identifier : null,
    );
    try {
      await _users.addBeneficiary(beneficiary);
    } on ZlApiException {
      return;
    }
  }
}
