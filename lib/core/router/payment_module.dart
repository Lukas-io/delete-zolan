import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/core/services/payment/payment_service.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/view/payment/payment_amount_screen.dart';
import 'package:zolan/view/payment/payment_currency_screen.dart';
import 'package:zolan/view/payment/payment_failed_screen.dart';
import 'package:zolan/view/payment/payment_home_screen.dart';
import 'package:zolan/view/payment/payment_pin_screen.dart';
import 'package:zolan/view/payment/payment_review_screen.dart';
import 'package:zolan/view/payment/payment_success_screen.dart';
import 'package:zolan/view/payment/recipient_details_screen.dart';
import 'package:zolan/view/payment/recipient_screen.dart';

class PaymentModule implements ZolanModule {
  const PaymentModule();

  static final GoRoute tabRoute = GoRoute(
    path: PaymentRoutes.payment,
    builder: (context, state) => const PaymentHomeScreen(),
  );

  static PaymentChannel _channelOf(GoRouterState state) =>
      PaymentChannel.fromCode(state.pathParameters['channel']);

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: PaymentRoutes.recipient,
      builder: (context, state) => RecipientScreen(channel: _channelOf(state)),
    ),
    GoRoute(
      path: PaymentRoutes.currency,
      builder: (context, state) =>
          PaymentCurrencyScreen(channel: _channelOf(state)),
    ),
    GoRoute(
      path: PaymentRoutes.recipientDetails,
      builder: (context, state) =>
          RecipientDetailsScreen(channel: _channelOf(state)),
    ),
    GoRoute(
      path: PaymentRoutes.amount,
      builder: (context, state) =>
          PaymentAmountScreen(channel: _channelOf(state)),
    ),
    GoRoute(
      path: PaymentRoutes.review,
      builder: (context, state) =>
          PaymentReviewScreen(channel: _channelOf(state)),
    ),
    GoRoute(
      path: PaymentRoutes.pin,
      builder: (context, state) => PaymentPinScreen(channel: _channelOf(state)),
    ),
    GoRoute(
      path: PaymentRoutes.success,
      builder: (context, state) =>
          PaymentSuccessScreen(channel: _channelOf(state)),
    ),
    GoRoute(
      path: PaymentRoutes.failed,
      builder: (context, state) =>
          PaymentFailedScreen(channel: _channelOf(state)),
    ),
  ];

  @override
  void bind() {
    Get.lazyPut<PaymentService>(
      () => PaymentService(
        Get.find<WalletRepository>(),
        Get.find<UserRepository>(),
        Get.find<SessionRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<PaymentController>(
      () => PaymentController(Get.find<PaymentService>()),
      fenix: true,
    );
  }
}
