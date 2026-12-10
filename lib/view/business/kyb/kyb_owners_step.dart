import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:zolan/controller/business/kyb_controller.dart';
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
import 'package:zolan/view/kyc/widgets/kyc_yes_no.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class KybOwnersStep extends StatelessWidget {
  const KybOwnersStep({super.key, required this.kyb});

  final KybController kyb;

  BusinessOptions get _options => kyb.options.value!;

  OwnerDraft get _draft => kyb.owners.draft.value;

  void _change(OwnerDraft value) => kyb.owners.change(value);

  String? _answer(BuildContext context, bool? value) =>
      value == null ? null : (value ? context.strings.kycYes : context.strings.kycNo);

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
      ZlToast.success(ZlL10n.strings.kybOwnerAdded);
    } else if (kyb.hasFieldErrors) {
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
          Builder(builder: (context) => Text(context.strings.kybAddedOwners, style: context.type.bodyBold)),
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
      final initial = _draft;
      return KeyedSubtree(
        key: ValueKey(kyb.owners.formRevision.value),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ..._personalFields(context, initial),
            const SizedBox(height: ZlSpace.s4),
            ..._identityFields(context, initial),
            const SizedBox(height: ZlSpace.s4),
            ..._roleFields(context),
          ],
        ),
      );
    });
  }

  List<Widget> _personalFields(BuildContext context, OwnerDraft initial) {
    return [
      KybTextField(
        label: context.strings.kybFullName,
        errors: kyb,
        field: 'fullName',
        initial: initial.fullName,
        capitalization: TextCapitalization.words,
        keyboardType: TextInputType.name,
        onChanged: (value) => _change(_draft.copyWith(fullName: value)),
      ),
      const SizedBox(height: ZlSpace.s4),
      KybTextField(
        label: context.strings.kybEmailAddress,
        errors: kyb,
        field: 'email',
        initial: initial.email,
        keyboardType: TextInputType.emailAddress,
        capitalization: TextCapitalization.none,
        onChanged: (value) => _change(_draft.copyWith(email: value)),
      ),
      const SizedBox(height: ZlSpace.s4),
      Obx(
        () => KybPhoneField(
          label: context.strings.kybPhoneNumber,
          errors: kyb,
          field: 'phone',
          placeholder: context.strings.kybPhonePlaceholder,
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
          label: context.strings.kybDateOfBirth,
          value: date == null ? null : DateFormat('dd/MM/yyyy').format(date),
          placeholder: context.strings.kybDateOfBirthPlaceholder,
          onTap: () => _pickBirthday(context),
        );
      }),
      const SizedBox(height: ZlSpace.s4),
      Obx(() {
        final label = BusinessOptions.labelOf(_options.genders, _draft.genderId);
        return ZlSelectField(
          label: context.strings.kybGender,
          value: label.isEmpty ? null : label,
          placeholder: context.strings.kybGender,
          onTap: () => pickKybOption(
            context,
            title: context.strings.kybGenderSheet,
            options: _options.genders,
            selectedId: _draft.genderId,
            onPicked: (id) => _change(_draft.copyWith(genderId: id)),
          ),
        );
      }),
      const SizedBox(height: ZlSpace.s4),
      KybTextField(
        label: context.strings.kybResidentialAddress,
        errors: kyb,
        field: 'residentialAddress',
        initial: initial.residentialAddress,
        capitalization: TextCapitalization.words,
        keyboardType: TextInputType.streetAddress,
        onChanged: (value) => _change(_draft.copyWith(residentialAddress: value)),
      ),
    ];
  }

  List<Widget> _identityFields(BuildContext context, OwnerDraft initial) {
    return [
      KybTextField(
        label: context.strings.kybOwnership,
        errors: kyb,
        field: 'ownership',
        initial: initial.ownership,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.done,
        onChanged: (value) => _change(_draft.copyWith(ownership: value)),
      ),
      const SizedBox(height: ZlSpace.s4),
      Obx(() {
        final label = BusinessOptions.labelOf(_options.idDocumentTypes, _draft.idDocumentTypeId);
        return ZlSelectField(
          label: context.strings.kybIdDocumentType,
          value: label.isEmpty ? null : label,
          placeholder: context.strings.kybIdDocumentTypePlaceholder,
          onTap: () => pickKybOption(
            context,
            title: context.strings.kybIdDocumentType,
            options: _options.idDocumentTypes,
            selectedId: _draft.idDocumentTypeId,
            onPicked: (id) => _change(_draft.copyWith(idDocumentTypeId: id)),
          ),
        );
      }),
      const SizedBox(height: ZlSpace.s4),
      Text(context.strings.kybIdDocumentUpload, style: context.type.bodyMedium),
      const SizedBox(height: ZlSpace.s1),
      Obx(() {
        final document = _draft.idDocument;
        return ZlUploadBox(
          prompt: context.strings.kybUploadFile,
          hint: context.strings.kybUploadFormats,
          fileName: document?.fileName,
          fileSize: document?.sizeLabel,
          removeLabel: context.strings.commonRemove,
          onPick: () => _pickId(context),
          onRemove: kyb.owners.removeIdDocument,
        );
      }),
    ];
  }

  List<Widget> _roleFields(BuildContext context) {
    return [
      Obx(
        () => KycYesNo(
          label: context.strings.kybIsDirector,
          value: _answer(context, _draft.isDirector),
          onChanged: (isYes) => _change(_draft.copyWith(isDirector: isYes)),
        ),
      ),
      const SizedBox(height: ZlSpace.s4),
      Obx(
        () => KycYesNo(
          label: context.strings.kybIsPoliticallyExposed,
          value: _answer(context, _draft.isPoliticallyExposed),
          onChanged: (isYes) => _change(_draft.copyWith(isPoliticallyExposed: isYes)),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return KybStepPage(
      title: context.strings.kybOwnersTitle,
      children: [
        ZlNoticeBanner(message: context.strings.kybOwnersNotice, tone: ZlNoticeTone.warning),
        _owners(),
        _form(context),
        Obx(
          () => ZlButton(
            label: context.strings.kybAddNew,
            variant: ZlButtonVariant.outlined,
            leading: ZlIcons.plus,
            onPressed: kyb.owners.canAddNew && !kyb.isSaving.value ? _addNew : null,
          ),
        ),
      ],
    );
  }
}
