import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/services/payment/zl_send_source.dart';
import 'package:zolan/core/services/zl_flow_origin.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_bar_scope.dart';
import 'package:zolan/design/widgets/zl_tab_bar.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final ZlTabScrollRegistry _scrollRegistry = ZlTabScrollRegistry();

  List<ZlTabItem> _items(BuildContext context) {
    final strings = context.strings;
    return [
      ZlTabItem(label: strings.commonTabHome, icon: ZlIcons.home, activeIcon: ZlIcons.homeFilled),
      ZlTabItem(label: strings.commonTabRates, icon: ZlIcons.rates, activeIcon: ZlIcons.ratesFilled),
      ZlTabItem(label: strings.commonTabPayment, icon: ZlIcons.payment, activeIcon: ZlIcons.paymentFilled),
      ZlTabItem(label: strings.commonTabAccount, icon: ZlIcons.account, activeIcon: ZlIcons.accountFilled),
    ];
  }

  void _select(int index) {
    final shell = widget.shell;
    _forgetFlowStart();
    if (index == shell.currentIndex && _scrollRegistry.scrollActiveRootToTop()) return;
    _goBranch(index);
  }

  void _goBranch(int index) {
    final shell = widget.shell;
    _forgetFlowStart();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  void _forgetFlowStart() {
    ZlSendSource.clear();
    ZlFlowOrigin.clear();
  }

  void _onPopInvoked(bool didPop, Object? result) {
    if (!didPop) _goBranch(0);
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        backgroundColor: context.colors.surface0,
        extendBody: true,
        body: ZlBottomBarScope(inset: ZlTabBar.heightOf(context), registry: _scrollRegistry, child: shell),
        bottomNavigationBar: ZlTabBar(items: _items(context), index: shell.currentIndex, onSelected: _select),
      ),
    );
  }
}
