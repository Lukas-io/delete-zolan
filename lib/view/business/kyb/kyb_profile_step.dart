import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_controller.dart';
import 'package:zolan/core/copy/kyb_copy.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/business_profile.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_fields.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_pickers.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_step_page.dart';

class KybProfileStep extends StatelessWidget {
  const KybProfileStep({super.key, required this.kyb});

  final KybController kyb;

  BusinessOptions get _options => kyb.options.value!;

  BusinessProfile get _profile => kyb.profile.profile.value;

  void _change(BusinessProfile value) => kyb.profile.change(value);

  Widget _select(
    BuildContext context, {
    required String label,
    required String placeholder,
    required String sheetTitle,
    required List<BusinessOption> options,
    required String? selectedId,
    required ValueChanged<String> onPicked,
    bool isSearchable = false,
  }) {
    final selected = BusinessOptions.labelOf(options, selectedId);
    return ZlSelectField(
      label: label,
      value: selected.isEmpty ? null : selected,
      placeholder: placeholder,
      onTap: () => pickKybOption(
        context,
        title: sheetTitle,
        options: options,
        selectedId: selectedId,
        onPicked: onPicked,
        isSearchable: isSearchable,
      ),
    );
  }

  List<Widget> _companyFields(BuildContext context, BusinessProfile initial) {
    return [
      Obx(
        () => _select(
          context,
          label: KybCopy.companyType,
          placeholder: KybCopy.companyTypePlaceholder,
          sheetTitle: KybCopy.companyTypeSheet,
          options: _options.companyTypes,
          selectedId: _profile.companyTypeId,
          onPicked: (id) => _change(_profile.copyWith(companyTypeId: id)),
        ),
      ),
      KybTextField(
        label: KybCopy.registrationNumber,
        errors: kyb,
        field: 'registrationNumber',
        initial: initial.registrationNumber,
        capitalization: TextCapitalization.characters,
        onChanged: (value) => _change(_profile.copyWith(registrationNumber: value)),
      ),
      KybTextField(
        label: KybCopy.tradingName,
        errors: kyb,
        field: 'tradingName',
        helper: KybCopy.tradingNameHelper,
        initial: initial.tradingName,
        capitalization: TextCapitalization.words,
        onChanged: (value) => _change(_profile.copyWith(tradingName: value)),
      ),
      KybTextField(
        label: KybCopy.description,
        errors: kyb,
        field: 'description',
        initial: initial.description,
        onChanged: (value) => _change(_profile.copyWith(description: value)),
      ),
    ];
  }

  List<Widget> _contactFields(BuildContext context, BusinessProfile initial) {
    return [
      KybTextField(
        label: KybCopy.email,
        errors: kyb,
        field: 'email',
        initial: initial.email,
        keyboardType: TextInputType.emailAddress,
        capitalization: TextCapitalization.none,
        onChanged: (value) => _change(_profile.copyWith(email: value)),
      ),
      KybTextField(
        label: KybCopy.taxId,
        errors: kyb,
        field: 'taxId',
        initial: initial.taxId,
        capitalization: TextCapitalization.characters,
        onChanged: (value) => _change(_profile.copyWith(taxId: value)),
      ),
      Obx(
        () => _select(
          context,
          label: KybCopy.industry,
          placeholder: KybCopy.industryPlaceholder,
          sheetTitle: KybCopy.industrySheet,
          options: _options.industries,
          selectedId: _profile.industryId,
          isSearchable: true,
          onPicked: (id) => _change(_profile.copyWith(industryId: id)),
        ),
      ),
      Obx(
        () => KybPhoneField(
          label: KybCopy.phone,
          errors: kyb,
          field: 'phone',
          placeholder: KybCopy.phonePlaceholder,
          dial: _profile.phoneDialCode,
          initial: initial.phone,
          onChanged: (value) => _change(_profile.copyWith(phone: value)),
          onDialChanged: (dial) => _change(_profile.copyWith(phoneDialCode: dial)),
        ),
      ),
    ];
  }

  List<Widget> _activityFields(BuildContext context, BusinessProfile initial) {
    return [
      Obx(
        () => _select(
          context,
          label: KybCopy.annualTurnover,
          placeholder: KybCopy.select,
          sheetTitle: KybCopy.annualTurnoverSheet,
          options: _options.annualTurnovers,
          selectedId: _profile.annualTurnoverId,
          onPicked: (id) => _change(_profile.copyWith(annualTurnoverId: id)),
        ),
      ),
      Obx(
        () => _select(
          context,
          label: KybCopy.incomeSource,
          placeholder: KybCopy.select,
          sheetTitle: KybCopy.incomeSourceSheet,
          options: _options.incomeSources,
          selectedId: _profile.incomeSourceId,
          onPicked: (id) => _change(_profile.copyWith(incomeSourceId: id)),
        ),
      ),
      Obx(
        () => _select(
          context,
          label: KybCopy.monthlyVolume,
          placeholder: KybCopy.select,
          sheetTitle: KybCopy.monthlyVolumeSheet,
          options: _options.monthlyVolumes,
          selectedId: _profile.monthlyVolumeId,
          onPicked: (id) => _change(_profile.copyWith(monthlyVolumeId: id)),
        ),
      ),
      Obx(
        () => _select(
          context,
          label: KybCopy.payoutCount,
          placeholder: KybCopy.select,
          sheetTitle: KybCopy.payoutCountSheet,
          options: _options.payoutCounts,
          selectedId: _profile.payoutCountId,
          onPicked: (id) => _change(_profile.copyWith(payoutCountId: id)),
        ),
      ),
      KybTextField(
        label: KybCopy.website,
        errors: kyb,
        field: 'website',
        placeholder: KybCopy.websitePlaceholder,
        initial: initial.website,
        keyboardType: TextInputType.url,
        capitalization: TextCapitalization.none,
        onChanged: (value) => _change(_profile.copyWith(website: value)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final initial = _profile;
    return KybStepPage(
      title: KybCopy.infoTitle,
      children: [
        ..._companyFields(context, initial),
        ..._contactFields(context, initial),
        ..._activityFields(context, initial),
      ],
    );
  }
}
