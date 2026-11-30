import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:share_plus/share_plus.dart';
import 'package:zolan/controller/home/transaction_detail_controller.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_list.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:zolan/design/widgets/zl_share_origin.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/view/home/widgets/home_format.dart';

class TransactionDetailScreen extends StatefulWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  final TransactionDetailController _detail = Get.find<TransactionDetailController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _detail.load(widget.transactionId));
  }

  // TODO(off-design): hidden until the new design includes it
  // Future<void> _share(BuildContext buttonContext, TransactionRecord record) async {
  //   await SharePlus.instance.share(
  //     ShareParams(
  //       text: HomeFormat.receiptOf(record),
  //       subject: HomeCopy.receiptTitle,
  //       sharePositionOrigin: zlShareOriginOf(buttonContext),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = _detail.state.value;
      final record = _detail.record.value;
      final isReady = state == LoadState.loaded && record != null && record.id == widget.transactionId;
      return ZlScaffold(
        appBar: const ZlAppBar(title: HomeCopy.transactionSummary),
        bottom: isReady ? _actions(record) : null,
        body: ZlHandoff(
          value: isReady ? LoadState.loaded : state,
          child: isReady
              ? _summary(record)
              : state == LoadState.failed
              ? ZlStateCard(onAction: () => _detail.load(widget.transactionId))
              : const ZlContentSpinner(),
        ),
      );
    }).shielded('transaction_detail');
  }

  Widget _actions(TransactionRecord record) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // TODO(off-design): hidden until the new design includes it
        // Builder(
        //   builder: (buttonContext) =>
        //       ZlButton(label: HomeCopy.downloadReceipt, onPressed: () => _share(buttonContext, record)),
        // ),
        // const SizedBox(height: ZlSpace.s4),
        ZlButton(
          label: HomeCopy.reportTransaction,
          variant: ZlButtonVariant.destructive,
          onPressed: () => context.push(AccountRoutes.support),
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
      (HomeCopy.recipient, record.counterparty),
      if (rate.isNotEmpty) (HomeCopy.exchangeRate, rate),
      (HomeCopy.transactionType, HomeFormat.typeLabel(record)),
      (HomeCopy.status, record.status.label),
      (HomeCopy.dateAndTime, ZlFormat.ordinalDateTime(record.createdAt)),
      (HomeCopy.reference, record.reference),
      if (note != null) (HomeCopy.description, note),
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
