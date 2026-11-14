import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_bar_scope.dart';
import 'package:zolan/design/widgets/zl_tab_bar.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const List<ZlTabItem> _items = [
    ZlTabItem(label: Copy.tabHome, icon: ZlIcons.home, activeIcon: ZlIcons.homeFilled),
    ZlTabItem(label: Copy.tabRates, icon: ZlIcons.rates, activeIcon: ZlIcons.ratesFilled),
    ZlTabItem(label: Copy.tabPayment, icon: ZlIcons.payment, activeIcon: ZlIcons.paymentFilled),
    ZlTabItem(label: Copy.tabAccount, icon: ZlIcons.account, activeIcon: ZlIcons.accountFilled),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface0,
      extendBody: true,
      body: ZlBottomBarScope(inset: ZlTabBar.heightOf(context), child: shell),
      bottomNavigationBar: ZlTabBar(
        items: _items,
        index: shell.currentIndex,
        onSelected: (index) => shell.goBranch(index, initialLocation: index == shell.currentIndex),
      ),
    );
  }
}
