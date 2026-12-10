import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_controller.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/design/widgets/zl_pickers.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_upload_box.dart';
import 'package:zolan/model/business/business_address.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/view/business/kyb/kyb_file_source_sheet.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_fields.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_pickers.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_step_page.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class KybAddressStep extends StatelessWidget {
  const KybAddressStep({super.key, required this.kyb});

  final KybController kyb;

  BusinessOptions get _options => kyb.options.value!;

  BusinessAddress get _address => kyb.address.address.value;

  void _change(BusinessAddress value) => kyb.address.change(value);

  Future<void> _pickCountry(BuildContext context) async {
    final picked = await showZlCountrySheet(
      context,
      title: context.strings.authSignupCountrySheetTitle,
      selected: ZlCountries.to.byCountry(_address.country),
    );
    if (picked != null) _change(_address.copyWith(country: picked.name));
  }

  Future<void> _pickProof(BuildContext context) async {
    final file = await chooseKybFile(context);
    if (file != null) kyb.address.attachProof(file);
  }

  Widget _countryField(BuildContext context) {
    final current = ZlCountries.to.byCountry(_address.country);
    return ZlSelectField(
      label: context.strings.kybCountry,
      value: current?.name,
      placeholder: context.strings.kybCountryPlaceholder,
      leading: current == null ? null : ZlFlag(asset: current.flagAsset, size: ZlSize.flagRow),
      onTap: () => _pickCountry(context),
    );
  }

  Widget _proofUpload(BuildContext context) {
    final proof = _address.proof;
    final typeLabel = BusinessOptions.labelOf(_options.proofOfAddressTypes, _address.proofType);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.strings.kybUploadProof(typeLabel), style: context.type.bodyMedium),
        const SizedBox(height: ZlSpace.s1),
        ZlUploadBox(
          prompt: context.strings.kybUploadFile,
          hint: context.strings.kybUploadFormats,
          fileName: proof?.fileName,
          fileSize: proof?.sizeLabel,
          removeLabel: context.strings.commonRemove,
          onPick: () => _pickProof(context),
          onRemove: kyb.address.removeProof,
        ),
        if (proof != null) ...[
          const SizedBox(height: ZlSpace.s2),
          Text(context.strings.kybProofHelper, style: context.type.body.copyWith(color: context.colors.inkSubtle)),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = _address;
    return KybStepPage(
      title: context.strings.kybAddressTitle,
      children: [
        KybTextField(
          label: context.strings.kybStreet,
          errors: kyb,
          field: 'street',
          initial: initial.street,
          capitalization: TextCapitalization.words,
          keyboardType: TextInputType.streetAddress,
          autofillHints: const [AutofillHints.streetAddressLine1],
          onChanged: (value) => _change(_address.copyWith(street: value)),
        ),
        KybTextField(
          label: context.strings.kybCity,
          errors: kyb,
          field: 'city',
          initial: initial.city,
          capitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.addressCity],
          onChanged: (value) => _change(_address.copyWith(city: value)),
        ),
        Obx(() {
          final label = BusinessOptions.labelOf(_options.states, _address.state);
          return ZlSelectField(
            label: context.strings.kybState,
            value: label.isEmpty ? null : label,
            placeholder: context.strings.kybState,
            onTap: () => pickKybOption(
              context,
              title: context.strings.kybStateSheet,
              options: _options.states,
              selectedId: _address.state,
              isSearchable: true,
              onPicked: (id) => _change(_address.copyWith(state: id)),
            ),
          );
        }),
        Obx(() => _countryField(context)),
        KybTextField(
          label: context.strings.kybPostalCode,
          errors: kyb,
          field: 'postalCode',
          initial: initial.postalCode,
          capitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.postalCode],
          onChanged: (value) => _change(_address.copyWith(postalCode: value)),
        ),
        Obx(() {
          final label = BusinessOptions.labelOf(_options.proofOfAddressTypes, _address.proofType);
          return ZlSelectField(
            label: context.strings.kybProofType,
            value: label.isEmpty ? null : label,
            placeholder: context.strings.kybProofTypePlaceholder,
            onTap: () => pickKybOption(
              context,
              title: context.strings.kybProofSheet,
              options: _options.proofOfAddressTypes,
              selectedId: _address.proofType,
              onPicked: kyb.address.changeProofType,
            ),
          );
        }),
        Obx(() => _address.proofType.isEmpty ? const SizedBox.shrink() : _proofUpload(context)),
      ],
    );
  }
}
