import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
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
          label: context.strings.kybCompanyType,
          placeholder: context.strings.kybCompanyTypePlaceholder,
          sheetTitle: context.strings.kybCompanyTypeSheet,
          options: _options.companyTypes,
          selectedId: _profile.companyTypeId,
          onPicked: (id) => _change(_profile.copyWith(companyTypeId: id)),
        ),
      ),
      KybTextField(
        label: context.strings.kybRegistrationNumber,
        errors: kyb,
        field: 'registrationNumber',
        initial: initial.registrationNumber,
        capitalization: TextCapitalization.characters,
        onChanged: (value) => _change(_profile.copyWith(registrationNumber: value)),
      ),
      KybTextField(
        label: context.strings.kybTradingName,
        errors: kyb,
        field: 'tradingName',
        helper: context.strings.kybTradingNameHelper,
        initial: initial.tradingName,
        capitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.organizationName],
        onChanged: (value) => _change(_profile.copyWith(tradingName: value)),
      ),
      KybTextField(
        label: context.strings.kybDescription,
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
        label: context.strings.kybEmail,
        errors: kyb,
        field: 'email',
        initial: initial.email,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        capitalization: TextCapitalization.none,
        onChanged: (value) => _change(_profile.copyWith(email: value)),
      ),
      KybTextField(
        label: context.strings.kybTaxId,
        errors: kyb,
        field: 'taxId',
        initial: initial.taxId,
        capitalization: TextCapitalization.characters,
        onChanged: (value) => _change(_profile.copyWith(taxId: value)),
      ),
      Obx(
        () => _select(
          context,
          label: context.strings.kybIndustry,
          placeholder: context.strings.kybIndustryPlaceholder,
          sheetTitle: context.strings.kybIndustrySheet,
          options: _options.industries,
          selectedId: _profile.industryId,
          isSearchable: true,
          onPicked: (id) => _change(_profile.copyWith(industryId: id)),
        ),
      ),
      Obx(
        () => KybPhoneField(
          label: context.strings.kybPhone,
          errors: kyb,
          field: 'phone',
          placeholder: context.strings.kybPhonePlaceholder,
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
          label: context.strings.kybAnnualTurnover,
          placeholder: context.strings.kybSelect,
          sheetTitle: context.strings.kybAnnualTurnoverSheet,
          options: _options.annualTurnovers,
          selectedId: _profile.annualTurnoverId,
          onPicked: (id) => _change(_profile.copyWith(annualTurnoverId: id)),
        ),
      ),
      Obx(
        () => _select(
          context,
          label: context.strings.kybIncomeSource,
          placeholder: context.strings.kybSelect,
          sheetTitle: context.strings.kybIncomeSourceSheet,
          options: _options.incomeSources,
          selectedId: _profile.incomeSourceId,
          onPicked: (id) => _change(_profile.copyWith(incomeSourceId: id)),
        ),
      ),
      Obx(
        () => _select(
          context,
          label: context.strings.kybMonthlyVolume,
          placeholder: context.strings.kybSelect,
          sheetTitle: context.strings.kybMonthlyVolumeSheet,
          options: _options.monthlyVolumes,
          selectedId: _profile.monthlyVolumeId,
          onPicked: (id) => _change(_profile.copyWith(monthlyVolumeId: id)),
        ),
      ),
      Obx(
        () => _select(
          context,
          label: context.strings.kybPayoutCount,
          placeholder: context.strings.kybSelect,
          sheetTitle: context.strings.kybPayoutCountSheet,
          options: _options.payoutCounts,
          selectedId: _profile.payoutCountId,
          onPicked: (id) => _change(_profile.copyWith(payoutCountId: id)),
        ),
      ),
      KybTextField(
        label: context.strings.kybWebsite,
        errors: kyb,
        field: 'website',
        placeholder: context.strings.kybWebsitePlaceholder,
        initial: initial.website,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.url],
        capitalization: TextCapitalization.none,
        onChanged: (value) => _change(_profile.copyWith(website: value)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final initial = _profile;
    return KybStepPage(
      title: context.strings.kybInfoTitle,
      children: [
        ..._companyFields(context, initial),
        ..._contactFields(context, initial),
        ..._activityFields(context, initial),
      ],
    );
  }
}
