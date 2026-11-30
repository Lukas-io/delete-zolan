import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/account_module.dart';
import 'package:zolan/core/router/home_module.dart';
import 'package:zolan/core/router/payment_module.dart';
import 'package:zolan/core/router/rates_module.dart';
import 'package:zolan/core/router/route_depth.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/shell/main_shell.dart';
import 'package:zolan/core/router/zl_nav.dart';

class ShellModule implements ZolanModule {
  const ShellModule();

  @override
  List<RouteBase> get routes => [
    StatefulShellRoute.indexedStack(
      pageBuilder: (context, state, shell) => ZlPage<void>(
        key: state.pageKey,
        child: MainShell(shell: shell),
      ),
      branches: [
        StatefulShellBranch(observers: zlNavigatorObservers(), routes: [HomeModule.tabRoute]),
        StatefulShellBranch(observers: zlNavigatorObservers(), routes: [RatesModule.tabRoute]),
        StatefulShellBranch(observers: zlNavigatorObservers(), routes: [PaymentModule.tabRoute]),
        StatefulShellBranch(observers: zlNavigatorObservers(), routes: [AccountModule.tabRoute]),
      ],
    ),
  ];

  @override
  void bind() {}
}
