import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/security/zl_temp_files.dart';
import 'package:zolan/core/services/zl_widget_capture.dart';
import 'package:zolan/design/widgets/zl_share_origin.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/view/home/widgets/receipt_image.dart';

// TODO(api): GAPS S112, the receipt should be issued by the server
Future<void> shareReceipt(BuildContext context, BuildContext buttonContext, TransactionRecord record) async {
  final subject = context.strings.transactionsReceiptTitle;
  final origin = zlShareOriginOf(buttonContext);
  await precacheImage(const AssetImage(ReceiptImage.logoAsset), context);
  if (!context.mounted) return;
  final bytes = await ZlWidgetCapture.png(
    context,
    child: ReceiptImage(record: record),
    width: ReceiptImage.width,
  );
  final file = await ZlTempFiles.create('zolan_receipt_${_fileStem(record.reference)}.png', bytes);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'image/png')],
      subject: subject,
      sharePositionOrigin: origin,
    ),
  );
}

String _fileStem(String reference) => reference.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
