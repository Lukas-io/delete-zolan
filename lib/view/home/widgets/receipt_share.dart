import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/core/copy/transactions_copy.dart';
import 'package:zolan/design/widgets/zl_share_origin.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/view/home/widgets/home_format.dart';

Future<void> shareReceipt(BuildContext buttonContext, TransactionRecord record) {
  return SharePlus.instance.share(
    ShareParams(
      text: HomeFormat.receiptOf(record),
      subject: TransactionsCopy.receiptTitle,
      sharePositionOrigin: zlShareOriginOf(buttonContext),
    ),
  );
}
