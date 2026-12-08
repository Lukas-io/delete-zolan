import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/design/widgets/zl_share_origin.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/core/format/home_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

Future<void> shareReceipt(BuildContext context, BuildContext buttonContext, TransactionRecord record) {
  return SharePlus.instance.share(
    ShareParams(
      text: HomeFormat.receiptOf(record),
      subject: context.strings.transactionsReceiptTitle,
      sharePositionOrigin: zlShareOriginOf(buttonContext),
    ),
  );
}
