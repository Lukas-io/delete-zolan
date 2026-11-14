import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';

class AccountActivityScreen extends StatelessWidget {
  const AccountActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brand = context.colors.brand;
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.activityTitle),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AccountSimpleRow(
            title: AccountCopy.statementOfAccount,
            leading: ZlIcon(ZlIcons.scroll, color: brand),
            showsChevron: true,
            onTap: () => context.push(AccountRoutes.statement),
          ).zlEnter(context),
          AccountSimpleRow(
            title: AccountCopy.transactionHistory,
            leading: ZlIcon(ZlIcons.scroll, color: brand),
            showsChevron: true,
            onTap: () => context.push(AccountRoutes.transactions),
          ).zlEnter(context, index: 1),
        ],
      ),
    );
  }
}
