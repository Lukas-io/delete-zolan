import 'package:zolan/core/copy/kyc_copy.dart';

enum KycFieldKind { single, multi, text, yesNo }

class KycField {
  const KycField({
    required this.id,
    required this.label,
    required this.kind,
    this.sheetTitle = '',
    this.options = const [],
    this.placeholder = KycCopy.select,
    this.shownWhenYes,
  });

  final String id;
  final String label;
  final KycFieldKind kind;
  final String sheetTitle;
  final List<String> options;
  final String placeholder;
  final String? shownWhenYes;
}

class KycPage {
  const KycPage({required this.title, required this.fields});

  final String title;
  final List<KycField> fields;
}

abstract final class KycForm {
  static const String yes = 'yes';
  static const String no = 'no';

  static const List<KycPage> pages = [
    KycPage(
      title: KycCopy.employmentTitle,
      fields: [
        KycField(
          id: 'employmentStatus',
          label: KycCopy.employmentStatus,
          kind: KycFieldKind.single,
          sheetTitle: KycCopy.employmentStatusSheet,
          options: KycCopy.employmentStatuses,
        ),
        KycField(
          id: 'occupation',
          label: KycCopy.occupation,
          kind: KycFieldKind.text,
          placeholder: KycCopy.occupationPlaceholder,
        ),
        KycField(id: 'employer', label: KycCopy.employer, kind: KycFieldKind.text, placeholder: KycCopy.enter),
        KycField(
          id: 'jobTitle',
          label: KycCopy.jobTitle,
          kind: KycFieldKind.text,
          placeholder: KycCopy.jobTitlePlaceholder,
        ),
        KycField(
          id: 'residence',
          label: KycCopy.residence,
          kind: KycFieldKind.single,
          sheetTitle: KycCopy.nationalitySheet,
          options: KycCopy.countries,
          placeholder: KycCopy.residencePlaceholder,
        ),
        KycField(
          id: 'monthlyIncome',
          label: KycCopy.monthlyIncome,
          kind: KycFieldKind.single,
          sheetTitle: KycCopy.monthlyIncomeSheet,
          options: KycCopy.monthlyIncomes,
          placeholder: KycCopy.monthlyIncomePlaceholder,
        ),
      ],
    ),
    KycPage(
      title: KycCopy.fundsTitle,
      fields: [
        KycField(
          id: 'fundsSource',
          label: KycCopy.fundsSource,
          kind: KycFieldKind.multi,
          sheetTitle: KycCopy.fundsSourceSheet,
          options: KycCopy.fundsSources,
        ),
        KycField(
          id: 'fundsReceive',
          label: KycCopy.fundsReceive,
          kind: KycFieldKind.multi,
          sheetTitle: KycCopy.fundsReceiveSheet,
          options: KycCopy.fundsReceiveMethods,
        ),
        KycField(id: 'fundsOwnAccounts', label: KycCopy.fundsOwnAccounts, kind: KycFieldKind.yesNo),
        KycField(id: 'fundsCanProve', label: KycCopy.fundsCanProve, kind: KycFieldKind.yesNo),
        KycField(
          id: 'fundsDocuments',
          label: KycCopy.fundsDocuments,
          kind: KycFieldKind.multi,
          sheetTitle: KycCopy.fundsDocumentsSheet,
          options: KycCopy.fundsDocumentsOptions,
          shownWhenYes: 'fundsCanProve',
        ),
      ],
    ),
    KycPage(
      title: KycCopy.wealthTitle,
      fields: [
        KycField(
          id: 'wealthSource',
          label: KycCopy.wealthSource,
          kind: KycFieldKind.multi,
          sheetTitle: KycCopy.wealthSourceSheet,
          options: KycCopy.wealthSources,
        ),
        KycField(
          id: 'wealthYears',
          label: KycCopy.wealthYears,
          kind: KycFieldKind.single,
          sheetTitle: KycCopy.wealthYearsSheet,
          options: KycCopy.wealthYearsOptions,
        ),
      ],
    ),
    KycPage(
      title: KycCopy.useTitle,
      fields: [
        KycField(
          id: 'usePurpose',
          label: KycCopy.usePurpose,
          kind: KycFieldKind.multi,
          sheetTitle: KycCopy.usePurposeSheet,
          options: KycCopy.usePurposes,
        ),
        KycField(
          id: 'useCountries',
          label: KycCopy.useCountries,
          kind: KycFieldKind.multi,
          sheetTitle: KycCopy.nationalitySheet,
          options: KycCopy.countries,
        ),
        KycField(
          id: 'useVolume',
          label: KycCopy.useVolume,
          kind: KycFieldKind.single,
          sheetTitle: KycCopy.useVolumeSheet,
          options: KycCopy.useVolumes,
        ),
        KycField(
          id: 'useAverage',
          label: KycCopy.useAverage,
          kind: KycFieldKind.single,
          sheetTitle: KycCopy.useAverageSheet,
          options: KycCopy.useAverages,
        ),
        KycField(
          id: 'useFrequency',
          label: KycCopy.useFrequency,
          kind: KycFieldKind.single,
          sheetTitle: KycCopy.useFrequencySheet,
          options: KycCopy.useFrequencies,
        ),
        KycField(
          id: 'useFor',
          label: KycCopy.useFor,
          kind: KycFieldKind.single,
          sheetTitle: KycCopy.useForSheet,
          options: KycCopy.useForOptions,
        ),
      ],
    ),
    KycPage(
      title: KycCopy.recipientTitle,
      fields: [
        KycField(
          id: 'recipientWho',
          label: KycCopy.recipientWho,
          kind: KycFieldKind.multi,
          sheetTitle: KycCopy.recipientWhoSheet,
          options: KycCopy.recipientWhoOptions,
        ),
        KycField(
          id: 'recipientRelationship',
          label: KycCopy.recipientRelationship,
          kind: KycFieldKind.text,
          placeholder: KycCopy.enter,
        ),
        KycField(
          id: 'recipientPurpose',
          label: KycCopy.recipientPurpose,
          kind: KycFieldKind.multi,
          sheetTitle: KycCopy.recipientPurposeSheet,
          options: KycCopy.transferPurposes,
        ),
        KycField(id: 'recipientThirdParty', label: KycCopy.recipientThirdParty, kind: KycFieldKind.yesNo),
      ],
    ),
    KycPage(
      title: KycCopy.pepTitle,
      fields: [
        KycField(id: 'pepPosition', label: KycCopy.pepPosition, kind: KycFieldKind.yesNo),
        KycField(id: 'pepAssociate', label: KycCopy.pepAssociate, kind: KycFieldKind.yesNo),
      ],
    ),
  ];
}
