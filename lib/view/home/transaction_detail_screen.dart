import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/home/transaction_detail_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/services/zl_support.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/core/format/home_format.dart';
import 'package:zolan/view/home/widgets/receipt_share.dart';
import 'package:zolan/core/l10n/zl_receipt_labels.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class TransactionDetailScreen extends StatefulWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  final TransactionDetailController _detail = Get.find<TransactionDetailController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = _detail.state.value;
      final record = _detail.record.value;
      final isReady = state == LoadState.loaded && record != null && record.id == widget.transactionId;
      return ZlScaffold(
        appBar: ZlAppBar(title: context.strings.transactionsSummary),
        bottom: isReady ? _actions(record) : null,
        body: ZlHandoff(
          value: isReady ? LoadState.loaded : state,
          // TODO(design) N27: transaction detail loading and error states
          child: isReady
              ? _summary(record)
              : state == LoadState.failed
              ? ZlStateCard(onAction: _detail.load)
              : const ZlContentSpinner(),
        ),
      );
    }).shielded('transaction_detail');
  }

  Widget _actions(TransactionRecord record) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Builder(
          builder: (buttonContext) => ZlButton(
            label: context.strings.transactionsDownloadReceipt,
            onPressed: () => shareReceipt(context, buttonContext, record),
          ),
        ),
        const SizedBox(height: ZlSpace.s4),
        ZlButton(
          // TODO(api): GAPS S111, reporting should create a support ticket
          label: context.strings.transactionsReportTransaction,
          variant: ZlButtonVariant.destructive,
          onPressed: ZlSupport.open,
        ),
      ],
    );
  }

  Widget _summary(TransactionRecord record) {
    final c = context.colors;
    final rate = HomeFormat.rateOf(record);
    final amountColor = record.isFailed ? c.inkSubtle : (record.isCredit ? c.success : c.danger);
    final note = record.note;
    // TODO(design): N4 transaction detail fields and pending, failed and reversed variants
    final rows = <(String, String)>[
      (context.strings.transactionsRecipient, record.counterparty),
      if (rate.isNotEmpty) (context.strings.transactionsExchangeRate, rate),
      (context.strings.transactionsTransactionType, context.strings.transactionTypeOf(record)),
      (context.strings.transactionsStatus, context.strings.transactionsStatusLabel(record.status.name)),
      (context.strings.transactionsDateAndTime, ZlFormat.ordinalDateTime(record.createdAt)),
      (context.strings.transactionsReference, record.reference),
      if (note != null) (context.strings.transactionsDescription, note),
    ];
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
          child: Text(
            ZlFormat.signedMoney(record.amount, credit: record.isCredit),
            textAlign: TextAlign.center,
            style: context.type.h2.copyWith(color: amountColor),
          ),
        ).zlEnter(context),
        for (var i = 0; i < rows.length; i++)
          ZlDetailRow(
            label: rows[i].$1,
            value: rows[i].$2,
            showsDivider: i < rows.length - 1,
          ).zlEnter(context, index: i + 1),
      ],
    );
  }
}
