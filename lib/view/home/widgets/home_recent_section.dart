import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_transaction_row.dart';
import 'package:zolan/model/transaction/transaction.dart';

class HomeRecentSection extends StatelessWidget {
  const HomeRecentSection({super.key, required this.recent});

  static const double _emptyHeight = 165;

  final List<TransactionRecord> recent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZlSectionHeader(
            title: context.strings.homeRecentTransactions,
            action: context.strings.commonSeeAll,
            onAction: () => context.push(HomeRoutes.transactions),
          ),
          SizedBox(height: recent.isEmpty ? ZlSpace.s4 : 0),
          if (recent.isEmpty)
            SizedBox(
              height: _emptyHeight,
              child: ZlEmptyState(
                title: context.strings.commonEmptyTransactionsTitle,
                body: context.strings.commonEmptyTransactionsBody,
                padding: EdgeInsets.zero,
              ),
            )
          else
            for (var i = 0; i < recent.length; i++)
              ZlTransactionRow.feed(
                transaction: recent[i],
                showsDivider: i < recent.length - 1,
                onTap: () => context.push(HomeRoutes.transactionDetailOf(recent[i].id)),
              ),
        ],
      ),
    );
  }
}
