import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_sliver_fade_in.dart';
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
      body: Obx(() {
        final state = _controller.state.value;
        final items = _controller.items.toList();
        final hasList = state == LoadState.loaded && items.isNotEmpty;
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, ZlSpace.s2),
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
            ),
            if (hasList)
              ZlSliverFadeIn(
                sliver: SliverPadding(
                  padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4),
                  sliver: SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) => AccountTransactionRow(
                      transaction: items[index],
                      onTap: () => context.push(HomeRoutes.transactionDetailOf(items[index].id)),
                    ).zlEnter(context, index: index),
                  ),
                ),
              )
            else
              SliverFillRemaining(hasScrollBody: false, child: _placeholder(state)),
          ],
        );
      }),
    );
  }

  Widget _placeholder(LoadState state) {
    return switch (state) {
      LoadState.failed => ZlStateCard(onAction: _controller.load),
      LoadState.loaded => const Center(
        child: ZlEmptyState(title: AccountCopy.noTransactionsTitle, body: AccountCopy.noTransactionsBody),
      ),
      _ => const ZlContentSpinner(size: 24),
    };
  }
}
