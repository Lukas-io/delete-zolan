import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:zolan/controller/business/kyb_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/kyb_copy.dart';
import 'package:zolan/core/copy/kyc_copy.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_date_picker.dart';
import 'package:zolan/design/widgets/zl_notice_banner.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/design/widgets/zl_upload_box.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/owner_draft.dart';
import 'package:zolan/view/business/kyb/kyb_file_source_sheet.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_fields.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_owner_row.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_pickers.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_step_page.dart';
import 'package:zolan/view/home/widgets/kyc_yes_no.dart';

class KybOwnersStep extends StatelessWidget {
  const KybOwnersStep({super.key, required this.kyb});

  final KybController kyb;

  BusinessOptions get _options => kyb.options.value!;

  OwnerDraft get _draft => kyb.owners.draft.value;

  void _change(OwnerDraft value) => kyb.owners.change(value);

  String? _answer(bool? value) => value == null ? null : (value ? KycCopy.yes : KycCopy.no);

  Future<void> _pickBirthday(BuildContext context) async {
    final today = DateTime.now();
    final rules = _options.ownerRules;
    final latest = DateTime(today.year - rules.minAgeYears, today.month, today.day);
    final picked = await showZlDatePicker(
      context,
      initial: _draft.dateOfBirth ?? latest,
      first: DateTime(today.year - rules.maxAgeYears),
      last: latest,
    );
    if (picked != null) {
      ZlHaptics.selectionChanged();
      _change(_draft.copyWith(dateOfBirth: picked));
    }
  }

  Future<void> _pickId(BuildContext context) async {
    final file = await chooseKybFile(context);
    if (file != null) kyb.owners.attachIdDocument(file);
  }

  Future<void> _addNew() async {
    if (await kyb.addOwner()) {
      ZlHaptics.success();
      ZlToast.success(KybCopy.ownerAdded);
    } else if (kyb.fieldErrors.hasAny) {
      ZlHaptics.error();
    }
  }

  Widget _owners() {
    return Obx(() {
      final owners = kyb.owners.owners;
      if (owners.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Builder(builder: (context) => Text(KybCopy.addedOwners, style: context.type.bodyBold)),
          const SizedBox(height: ZlSpace.s2),
          for (final owner in owners)
            KybOwnerRow(
              key: ValueKey(owner.id),
              owner: owner,
              onEdit: () => kyb.owners.edit(owner),
              onRemove: () => kyb.removeOwner(owner.id),
            ),
        ],
      );
    });
  }

  Widget _form(BuildContext context) {
    return Obx(() {
      final revision = kyb.owners.formRevision.value;
      final initial = _draft;
      return KeyedSubtree(
        key: ValueKey(revision),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KybTextField(
              label: KybCopy.fullName,
              errors: kyb.fieldErrors,
              field: 'fullName',
              initial: initial.fullName,
              capitalization: TextCapitalization.words,
              onChanged: (value) => _change(_draft.copyWith(fullName: value)),
            ),
            const SizedBox(height: ZlSpace.s4),
            KybTextField(
              label: KybCopy.emailAddress,
              errors: kyb.fieldErrors,
              field: 'email',
              initial: initial.email,
              keyboardType: TextInputType.emailAddress,
              capitalization: TextCapitalization.none,
              onChanged: (value) => _change(_draft.copyWith(email: value)),
            ),
            const SizedBox(height: ZlSpace.s4),
            Obx(
              () => KybPhoneField(
                label: KybCopy.phoneNumber,
                errors: kyb.fieldErrors,
                field: 'phone',
                placeholder: KybCopy.phonePlaceholder,
                dial: _draft.phoneDialCode,
                initial: initial.phone,
                onChanged: (value) => _change(_draft.copyWith(phone: value)),
                onDialChanged: (dial) => _change(_draft.copyWith(phoneDialCode: dial)),
              ),
            ),
            const SizedBox(height: ZlSpace.s4),
            Obx(() {
              final date = _draft.dateOfBirth;
              return ZlSelectField(
                label: KybCopy.dateOfBirth,
                value: date == null ? null : DateFormat('dd/MM/yyyy').format(date),
                placeholder: KybCopy.dateOfBirthPlaceholder,
                onTap: () => _pickBirthday(context),
              );
            }),
            const SizedBox(height: ZlSpace.s4),
            Obx(() {
              final label = BusinessOptions.labelOf(_options.genders, _draft.genderId);
              return ZlSelectField(
                label: KybCopy.gender,
                value: label.isEmpty ? null : label,
                placeholder: KybCopy.gender,
                onTap: () => pickKybOption(
                  context,
                  title: KybCopy.genderSheet,
                  options: _options.genders,
                  selectedId: _draft.genderId,
                  onPicked: (id) => _change(_draft.copyWith(genderId: id)),
                ),
              );
            }),
            const SizedBox(height: ZlSpace.s4),
            KybTextField(
              label: KybCopy.residentialAddress,
              errors: kyb.fieldErrors,
              field: 'residentialAddress',
              initial: initial.residentialAddress,
              capitalization: TextCapitalization.words,
              onChanged: (value) => _change(_draft.copyWith(residentialAddress: value)),
            ),
            const SizedBox(height: ZlSpace.s4),
            KybTextField(
              label: KybCopy.ownership,
              errors: kyb.fieldErrors,
              field: 'ownership',
              initial: initial.ownership,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) => _change(_draft.copyWith(ownership: value)),
            ),
            const SizedBox(height: ZlSpace.s4),
            Obx(() {
              final label = BusinessOptions.labelOf(_options.idDocumentTypes, _draft.idDocumentTypeId);
              return ZlSelectField(
                label: KybCopy.idDocumentType,
                value: label.isEmpty ? null : label,
                placeholder: KybCopy.idDocumentTypePlaceholder,
                onTap: () => pickKybOption(
                  context,
                  title: KybCopy.idDocumentType,
                  options: _options.idDocumentTypes,
                  selectedId: _draft.idDocumentTypeId,
                  onPicked: (id) => _change(_draft.copyWith(idDocumentTypeId: id)),
                ),
              );
            }),
            const SizedBox(height: ZlSpace.s4),
            Text(KybCopy.idDocumentUpload, style: context.type.bodyMedium),
            const SizedBox(height: ZlSpace.s1),
            Obx(() {
              final document = _draft.idDocument;
              return ZlUploadBox(
                prompt: KybCopy.uploadFile,
                hint: KybCopy.uploadFormats,
                fileName: document?.fileName,
                fileSize: document?.sizeLabel,
                removeLabel: Copy.remove,
                onPick: () => _pickId(context),
                onRemove: kyb.owners.removeIdDocument,
              );
            }),
            const SizedBox(height: ZlSpace.s4),
            Obx(
              () => KycYesNo(
                label: KybCopy.isDirector,
                value: _answer(_draft.isDirector),
                onChanged: (isYes) => _change(_draft.copyWith(isDirector: isYes)),
              ),
            ),
            const SizedBox(height: ZlSpace.s4),
            Obx(
              () => KycYesNo(
                label: KybCopy.isPoliticallyExposed,
                value: _answer(_draft.isPoliticallyExposed),
                onChanged: (isYes) => _change(_draft.copyWith(isPoliticallyExposed: isYes)),
              ),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return KybStepPage(
      title: KybCopy.ownersTitle,
      children: [
        const ZlNoticeBanner(message: KybCopy.ownersNotice, tone: ZlNoticeTone.warning),
        _owners(),
        _form(context),
        Obx(
          () => ZlButton(
            label: KybCopy.addNew,
            variant: ZlButtonVariant.outlined,
            leading: ZlIcons.plus,
            onPressed: kyb.owners.canAddNew && !kyb.isSaving.value ? _addNew : null,
          ),
        ),
      ],
    );
  }
}
