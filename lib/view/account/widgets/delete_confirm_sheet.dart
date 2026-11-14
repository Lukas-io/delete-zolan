import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/account/delete_account_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/view/account/widgets/account_danger_button.dart';

Future<bool> showDeleteConfirmSheet(BuildContext context, DeleteAccountController controller) async {
  controller.confirmation.value = '';
  final result = await showZlSheet<bool>(
    context,
    builder: (sheetContext) => _DeleteConfirmBody(
      controller: controller,
      onDeleted: () => Navigator.of(sheetContext).pop(true),
      onCancel: () => Navigator.of(sheetContext).pop(false),
    ),
  );
  return result ?? false;
}

class _DeleteConfirmBody extends StatelessWidget {
  const _DeleteConfirmBody({required this.controller, required this.onDeleted, required this.onCancel});

  final DeleteAccountController controller;
  final VoidCallback onDeleted;
  final VoidCallback onCancel;

  Future<void> _delete() async {
    if (await controller.delete()) onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: ZlSpace.s2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AccountCopy.deleteSheetTitle, style: context.type.h5),
          const SizedBox(height: ZlSpace.s1),
          Text(AccountCopy.deleteSheetBody, style: context.type.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: ZlSpace.s4),
          ZlTextField(
            autofocus: true,
            textInputAction: TextInputAction.done,
            onChanged: (value) => controller.confirmation.value = value,
            onSubmitted: (_) => _delete(),
          ),
          const SizedBox(height: ZlSpace.s4),
          Obx(
            () => AccountDangerButton(
              label: AccountCopy.deleteConfirm,
              isLoading: controller.isDeleting.value,
              onPressed: controller.isConfirmed ? _delete : null,
            ),
          ),
          const SizedBox(height: ZlSpace.s4),
          ZlButton(label: AccountCopy.cancel, onPressed: onCancel, variant: ZlButtonVariant.outlined),
        ],
      ),
    );
  }
}
