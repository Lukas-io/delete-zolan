import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_upload_box.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/view/business/kyb/kyb_file_source_sheet.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_step_page.dart';

class KybDocumentsStep extends StatelessWidget {
  const KybDocumentsStep({super.key, required this.kyb});

  final KybController kyb;

  Future<void> _pick(BuildContext context, BusinessDocumentSlot slot) async {
    final file = await chooseKybFile(context);
    if (file == null) return;
    if (await kyb.uploadDocument(slot.id, file)) ZlHaptics.landed();
  }

  Widget _slot(BuildContext context, BusinessDocumentSlot slot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(slot.label, style: context.type.bodyMedium),
        const SizedBox(height: ZlSpace.s1),
        Obx(() {
          final document = kyb.documents.documents[slot.id];
          return ZlUploadBox(
            prompt: context.strings.kybUploadFile,
            hint: context.strings.kybUploadFormats,
            isBusy: kyb.documents.busySlots.contains(slot.id),
            fileName: document?.fileName,
            fileSize: document?.sizeLabel,
            removeLabel: context.strings.commonRemove,
            onPick: () => _pick(context, slot),
            onRemove: () => kyb.removeDocument(slot.id),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return KybStepPage(
      title: context.strings.kybDocumentsTitle,
      children: [for (final slot in kyb.documents.slots) _slot(context, slot)],
    );
  }
}
