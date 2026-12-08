import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/controller/payment/payment_recipients_controller.dart';
import 'package:zolan/controller/payment/recipient_form_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/data/payee_repository.dart';
import 'package:zolan/core/data/payment_catalog_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/core/services/payment/payment_service.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/view/payment/payment_amount_screen.dart';
import 'package:zolan/view/payment/payment_currency_screen.dart';
import 'package:zolan/view/payment/payment_failed_screen.dart';
import 'package:zolan/view/payment/payment_pin_screen.dart';
import 'package:zolan/view/payment/payment_review_screen.dart';
import 'package:zolan/view/payment/payment_success_screen.dart';
import 'package:zolan/view/payment/recipient_details_screen.dart';
import 'package:zolan/view/payment/recipient_screen.dart';
import 'package:zolan/core/router/zl_flow_scope.dart';
import 'package:zolan/core/router/zl_nav.dart';

class PaymentModule implements ZolanModule {
  const PaymentModule();

  static final GoRoute tabRoute = GoRoute(
    path: PaymentRoutes.payment,
    builder: (context, state) => ZlFlowScope<PaymentRecipientsController>(
      create: () => PaymentRecipientsController(Get.find<PaymentService>()),
      child: const RecipientScreen(),
    ),
  );

  static PaymentChannel _channelOf(GoRouterState state) => PaymentChannel.fromCode(state.pathParameters['channel']);

  static PayoutCurrency? _payoutOf(GoRouterState state) {
    final code = state.uri.queryParameters[PaymentRoutes.payoutParam];
    return code == null ? null : PayoutCurrency.fromCode(code);
  }

  static ZlRoute _flowRoute(String path, Widget screen) {
    return ZlRoute(
      path: path,
      builder: (context, state) =>
          _PaymentFlowScope(channel: _channelOf(state), payout: _payoutOf(state), child: screen),
    );
  }

  @override
  List<RouteBase> get routes => [
    _flowRoute(PaymentRoutes.currency, const PaymentCurrencyScreen()),
    _flowRoute(PaymentRoutes.recipientDetails, const RecipientDetailsScreen()),
    _flowRoute(PaymentRoutes.amount, const PaymentAmountScreen()),
    _flowRoute(PaymentRoutes.review, const PaymentReviewScreen()),
    _flowRoute(PaymentRoutes.pin, const PaymentPinScreen()),
    _flowRoute(PaymentRoutes.success, const PaymentSuccessScreen()),
    _flowRoute(PaymentRoutes.failed, const PaymentFailedScreen()),
  ];

  static Future<void> _resumePending(ZlMoneyIntent intent) async {
    final record = await intent.resumePending();
    if (record != null) ZlToast.success(StepUpCopy.resumedApproved);
  }

  @override
  void bind() {
    final intent = Get.put(ZlMoneyIntent(Get.find<WalletRepository>()), permanent: true);
    Get.find<ZlSessionHub>().register('moneyIntent', (_) => intent.wipe());
    ever(Get.find<SessionController>().status, (status) {
      if (status == AuthStatus.signedIn) unawaited(_resumePending(intent));
    });
    Get.lazyPut<PaymentService>(
      () => PaymentService(
        Get.find<WalletRepository>(),
        Get.find<UserRepository>(),
        Get.find<PayeeRepository>(),
        Get.find<PaymentCatalogRepository>(),
        Get.find<ZlMoneyIntent>(),
        Get.find<ZlMoneyGuard>(),
      ),
      fenix: true,
    );
  }
}

class _PaymentFlowScope extends StatelessWidget {
  const _PaymentFlowScope({required this.channel, required this.payout, required this.child});

  final PaymentChannel channel;
  final PayoutCurrency? payout;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ZlFlowScope<PaymentRecipientsController>(
      create: () => PaymentRecipientsController(Get.find<PaymentService>()),
      child: ZlFlowScope<RecipientFormController>(
        create: () => RecipientFormController(Get.find<PaymentService>(), channel, payout: payout),
        child: ZlFlowScope<PaymentController>(
          create: () => PaymentController(
            Get.find<PaymentService>(),
            Get.find<PaymentRecipientsController>(),
            Get.find<RecipientFormController>(),
            Get.find<WalletController>(),
          ),
          child: child,
        ),
      ),
    );
  }
}
