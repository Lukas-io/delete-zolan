import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/design/motion/zl_reveal.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/motion/zl_sliver_fade_in.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/home/transactions_controller.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/home/transaction_type_option.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/transaction/transaction_filter.dart';
import 'package:zolan/design/widgets/zl_transaction_row.dart';
import 'package:zolan/view/home/widgets/transaction_filter_sheet.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/l10n/zl_option_labels.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TransactionsController _transactions = Get.find<TransactionsController>();
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final options = _transactions.options.value;
    if (options == null) return;
    final picked = await showTransactionFilterSheet(context, _transactions.filter.value, options);
    if (picked != null) _transactions.apply(picked);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(
        title: context.strings.transactionsTitle,
        trailing: Semantics(
          button: true,
          label: context.strings.transactionsFilters,
          excludeSemantics: true,
          child: ZlPressable.text(
            onTap: _openFilters,
            child: SizedBox.square(
              dimension: ZlSize.leading,
              child: Align(
                alignment: Alignment.centerRight,
                child: ZlIcon(ZlIcons.filter, size: ZlSize.iconBar, color: context.colors.ink),
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        final state = _transactions.state.value;
        final items = _transactions.items.toList();
        final hasList = state == LoadState.loaded && items.isNotEmpty;
        return ZlPullRefresh(
          onRefresh: _transactions.load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(child: _searchField()),
              SliverToBoxAdapter(
                child: ZlReveal(isVisible: _transactions.hasChips, child: _chips()),
              ),
              if (hasList)
                ZlSliverFadeIn(sliver: _list(items))
              else
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ZlHandoff(
                    value: (state, items.isEmpty),
                    // TODO(design) N10: loading and error states of the list
                    // TODO(design) N26: transactions list loading, error and no results for a search or filter
                    // TODO(design) N221: paging footer with loading and retry rows, no finance reference found on Mobbin
                    child: switch (state) {
                      LoadState.loaded => _empty(),
                      LoadState.failed => ZlStateCard(onAction: _transactions.load),
                      _ => const ZlContentSpinner(),
                    },
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, ZlSpace.s2),
      child: ZlTextField(
        controller: _search,
        placeholder: context.strings.commonSearch,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.search,
        textCapitalization: TextCapitalization.none,
        autocorrect: false,
        enableSuggestions: false,
        showsClear: true,
        leading: ZlIcon(ZlIcons.search, size: ZlSize.iconField, color: context.colors.inkPlaceholder),
        onChanged: _transactions.search,
      ),
    );
  }

  Widget _chips() {
    return Obx(() {
      final filter = _transactions.filter.value;
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, ZlSpace.s4, ZlSpace.gutter, ZlSpace.s3),
        child: Row(
          children: [
            Expanded(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.black, Colors.black, Colors.transparent],
                  stops: [0, 0.9, 1],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: ZlSpace.gutter),
                  child: Row(
                    children: [
                      if (filter.currency != null) _chip(filter.currency!.code, _transactions.removeCurrency),
                      if (filter.type != null)
                        _chip(
                          context.strings.transactionTypeLabel(TransactionTypeOption.of(filter.type)),
                          _transactions.removeType,
                        ),
                      if (filter.from != null || filter.to != null)
                        _chip(_dateLabel(filter), _transactions.removeDates),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: ZlSpace.s3),
            ZlPressable.text(
              onTap: _transactions.clearChips,
              child: Text(
                context.strings.commonClearAll,
                style: context.type.bodyBold.copyWith(color: context.colors.brand),
              ),
            ),
          ],
        ),
      );
    });
  }

  String _dateLabel(TransactionFilter filter) {
    final from = filter.from;
    final to = filter.to;
    if (from != null && to != null) return '${ZlFormat.numericDate(from)} - ${ZlFormat.numericDate(to)}';
    return ZlFormat.numericDate((from ?? to)!);
  }

  Widget _chip(String label, VoidCallback onRemove) {
    return Padding(
      padding: const EdgeInsets.only(right: ZlSpace.s2h),
      child: ZlChip(label: label, trailing: ZlIcons.close, onTap: onRemove),
    );
  }

  Widget _empty() {
    return Align(
      alignment: Alignment.topCenter,
      child: ZlEmptyState(
        title: context.strings.commonEmptyTransactionsTitle,
        body: context.strings.commonEmptyTransactionsBody,
        padding: EdgeInsets.zero,
        height: ZlSize.emptyBlock,
      ),
    );
  }

  Widget _list(List<TransactionRecord> items) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, ZlSpace.s6),
      sliver: SliverList.builder(
        itemCount: items.length,
        itemBuilder: (context, index) => ZlTransactionRow.feed(
          transaction: items[index],
          showsDivider: index < items.length - 1,
          onTap: () => context.push(HomeRoutes.transactionDetailOf(items[index].id)),
        ),
      ),
    );
  }
}
