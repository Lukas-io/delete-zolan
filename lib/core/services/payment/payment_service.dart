import 'package:zolan/core/data/payee_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/common/payment_channel.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:zolan/model/payment/payment_directory.dart';
import 'package:zolan/model/payment/payment_preview.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/payment/payment_result.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/model/wallet/wallet.dart';

class PaymentService {
  PaymentService(this._wallets, this._users, this._payees, this._intent, this._guard);

  final WalletRepository _wallets;
  final UserRepository _users;
  final PayeeRepository _payees;
  final ZlMoneyIntent _intent;
  final ZlMoneyGuard _guard;

  Future<List<Beneficiary>> recipients(PaymentChannel channel) => _users.getBeneficiaries(channel: channel);

  Future<void> removeRecipient(String id) => _users.deleteBeneficiary(id);

  Future<List<Wallet>> sendableWallets() async {
    final wallets = await _wallets.getWallets();
    return [
      for (final wallet in wallets)
        if (wallet.currency.isFiat) wallet,
    ];
  }

  Future<PaymentPreview> preview({required PaymentRecipient recipient, required Money amount}) {
    return _wallets.preview(recipient: recipient, amount: amount);
  }

  Future<String> lookupAccountName({
    required PayoutCurrency payout,
    required String accountNumber,
    String? bankName,
  }) async {
    final payee = await _payees.resolve(
      channel: PaymentChannel.bank,
      payout: payout,
      identifier: accountNumber,
      bankName: bankName,
    );
    return payee.name;
  }

  // TODO(off-design): hidden until the new design includes it
  // Future<({String id, String name})> readQrCode() async {
  //   final payee = await _payees.resolve(
  //     channel: PaymentChannel.alipay,
  //     payout: PayoutCurrency.cny,
  //     identifier: PaymentDirectory.mockQrId,
  //   );
  //   return (id: PaymentDirectory.mockQrId, name: payee.name);
  // }

  Future<PaymentResult> submit({
    required PaymentPreview preview,
    required TransactionAuth auth,
    required PaymentRecipient recipient,
    required bool savesRecipient,
    String? note,
  }) async {
    try {
      await _guard.require(GuardedAction.send, channel: recipient.channel);
    } on ZlApiException catch (error) {
      return _resultFor(error);
    }
    final trimmed = note?.trim() ?? '';
    final outcome = await _intent.run(
      kind: ZlMoneyKind.transfer,
      previewId: preview.id,
      fingerprint: _fingerprint(preview, recipient, trimmed),
      send: (key) => _wallets.send(previewId: preview.id, auth: auth, idempotencyKey: key, note: trimmed),
    );
    switch (outcome) {
      case ZlMoneyApproved(:final record):
        if (savesRecipient && recipient.beneficiary == null) await _save(recipient);
        return PaymentResult.approved(record);
      case ZlMoneyPending():
        return const PaymentResult.pending();
      case ZlMoneyRejected(:final error):
        return _resultFor(error);
    }
  }

  PaymentResult _resultFor(ZlApiException error) {
    return switch (error.code) {
      ZlErrorCode.pinIncorrect => const PaymentResult.wrongPin(),
      ZlErrorCode.pinLocked => const PaymentResult.pinLocked(),
      ZlErrorCode.rateLimited => PaymentResult.rateLimited(detail: error.message, retryAfter: _retryAfterOf(error)),
      ZlErrorCode.stepUpRequired => const PaymentResult.stepUpRequired(),
      _ => PaymentResult.failed(PaymentFailure.server, detail: error.message),
    };
  }

  Duration? _retryAfterOf(ZlApiException error) {
    final seconds = error.details['retryAfter'];
    return seconds is int ? Duration(seconds: seconds) : null;
  }

  String _fingerprint(PaymentPreview preview, PaymentRecipient recipient, String note) {
    return [
      'transfer',
      preview.id,
      preview.channel.code,
      recipient.identifier,
      preview.amount.currency.code,
      preview.amount.minor,
      preview.fee.minor,
      note,
    ].join('|');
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
      accountNumber: channel == PaymentChannel.bank ? recipient.identifier : null,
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
