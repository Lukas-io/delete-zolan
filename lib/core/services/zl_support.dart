import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/router/router.dart';

abstract final class ZlSupport {
  // TODO(api): S13 draft 33, open the Intercom chat once the SDK is added
  static Future<void> open() => ZolanRouter.router.push<void>(AccountRoutes.support);
}
