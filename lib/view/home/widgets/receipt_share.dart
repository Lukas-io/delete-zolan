import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/design/widgets/zl_share_origin.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/core/l10n/zl_receipt_labels.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

// TODO(api): GAPS S112, the receipt should be issued by the server
Future<void> shareReceipt(BuildContext context, BuildContext buttonContext, TransactionRecord record) {
  return SharePlus.instance.share(
    ShareParams(
      text: context.strings.receiptOf(record),
      subject: context.strings.transactionsReceiptTitle,
      sharePositionOrigin: zlShareOriginOf(buttonContext),
    ),
  );
}
