import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_transactions_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/account/widgets/account_transaction_row.dart';
import 'package:zolan/view/account/widgets/transaction_filter_sheet.dart';

class AccountTransactionsScreen extends StatefulWidget {
  const AccountTransactionsScreen({super.key});

  @override
  State<AccountTransactionsScreen> createState() => _AccountTransactionsScreenState();
}

class _AccountTransactionsScreenState extends State<AccountTransactionsScreen> {
  final AccountTransactionsController _controller = Get.find<AccountTransactionsController>();

  @override
  void initState() {
    super.initState();
    _controller.resetFilters();
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  Future<void> _openFilter() async {
    final result = await showTransactionFilterSheet(context, selected: _controller.type.value);
    if (result == null || !mounted) return;
    _controller.setType(result.type);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlScaffold(
      appBar: ZlAppBar(
        title: AccountCopy.transactionsTitle,
        trailing: Semantics(
          button: true,
          label: AccountCopy.filterTitle,
          excludeSemantics: true,
          child: ZlPressable.text(
            onTap: _openFilter,
            child: SizedBox.square(
              dimension: 44,
              child: Align(
                alignment: Alignment.centerRight,
                child: ZlIcon(ZlIcons.filter, color: c.ink),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: ZlTextField(
              placeholder: AccountCopy.searchPlaceholder,
              leading: ZlIcon(ZlIcons.search, size: ZlSize.iconField, color: c.inkPlaceholder),
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              enableSuggestions: false,
              showsClear: true,
              onChanged: _controller.search,
            ),
          ),
          const SizedBox(height: ZlSpace.s2),
          Expanded(child: Obx(_body)),
        ],
      ),
    );
  }

  Widget _body() {
    switch (_controller.state.value) {
      case LoadState.idle:
      case LoadState.loading:
        return const ZlContentSpinner(size: 24);
      case LoadState.failed:
        return ZlStateCard(onAction: _controller.load);
      case LoadState.loaded:
        final items = _controller.items;
        if (items.isEmpty) {
          return const ZlEmptyState(title: AccountCopy.noTransactionsTitle, body: AccountCopy.noTransactionsBody);
        }
        return ListView.builder(
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4),
          itemCount: items.length,
          itemBuilder: (context, index) => AccountTransactionRow(
            transaction: items[index],
            onTap: () => context.push(HomeRoutes.transactionDetailOf(items[index].id)),
          ).zlEnter(context, index: index),
        );
    }
  }
}
