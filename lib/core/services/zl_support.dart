import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/router/router.dart';

abstract final class ZlSupport {
  // TODO(api): GAPS S13, open the Intercom chat once the SDK is added
  static Future<void> open() => ZolanRouter.router.push<void>(AccountRoutes.support);
}
