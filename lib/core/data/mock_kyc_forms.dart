import 'package:zolan/core/data/mock_kyc_text.dart';
import 'package:zolan/model/kyc/kyc_form.dart';
import 'package:zolan/model/kyc/kyc_level.dart';

// TODO(api): GAPS S20 the forms, option lists and page order come from the server
abstract final class MockKycForms {
  static const String documentTypeId = 'documentType';
  static const String documentNumberId = 'documentNumber';
  static const String proofTypeId = 'proofType';
  static const String proofFileId = 'proofFile';
  static const String declarationsId = 'declarations';
  static const String nigeria = 'Nigeria';

  static const List<KycOption> countries = [
    KycOption(nigeria, flagAsset: 'assets/flags/ngn.svg'),
    KycOption('Ghana', flagAsset: 'assets/flags/ghs.svg'),
    KycOption('South Africa', flagAsset: 'assets/flags/zar.svg'),
    KycOption('Kenya', flagAsset: 'assets/flags/kes.svg'),
    KycOption('United States of America', flagAsset: 'assets/flags/usd.svg'),
    KycOption('China', flagAsset: 'assets/flags/cny.svg'),
  ];

  static KycFormSpec of(KycLevelKind kind) => switch (kind) {
    KycLevelKind.identity => _identity,
    KycLevelKind.address => _address,
    KycLevelKind.dueDiligence => _dueDiligence,
  };

  static List<KycOption> _options(List<String> labels) => [for (final label in labels) KycOption(label)];

  static KycField _country() {
    return const KycField(
      id: 'country',
      label: MockKycText.kycCountry,
      kind: KycFieldKind.single,
      sheetTitle: MockKycText.kycCountrySheet,
      options: countries,
      initial: nigeria,
    );
  }

  static KycField _text(String id, String label, {String placeholder = MockKycText.kycEnter}) {
    return KycField(id: id, label: label, kind: KycFieldKind.text, placeholder: placeholder);
  }

  static KycField _single(String id, String label, String sheet, List<KycOption> options, {String? placeholder}) {
    return KycField(
      id: id,
      label: label,
      kind: KycFieldKind.single,
      sheetTitle: sheet,
      options: options,
      placeholder: placeholder ?? MockKycText.kycSelect,
    );
  }

  static KycField _multi(String id, String label, String sheet, List<String> options) {
    return KycField(
      id: id,
      label: label,
      kind: KycFieldKind.multi,
      sheetTitle: sheet,
      options: _options(options),
      placeholder: MockKycText.kycSelect,
    );
  }

  static KycField _yesNo(String id, String label) => KycField(id: id, label: label, kind: KycFieldKind.yesNo);

  static KycPage _documentPage(String title, String label, String body, String documentLabel) {
    return KycPage(
      title: title,
      body: body,
      shownWhen: KycCondition(documentTypeId, documentLabel),
      fields: [_text(documentNumberId, label, placeholder: MockKycText.kycDocumentNumberPlaceholder)],
    );
  }

  static final KycFormSpec _identity = KycFormSpec(
    kind: KycLevelKind.identity,
    pages: [
      KycPage(
        title: MockKycText.kycIdentityTitle,
        fields: [
          _country(),
          // TODO(design): N72 the frame labels this field Country
          _single(
            documentTypeId,
            MockKycText.kycDocumentType,
            MockKycText.kycDocumentSheet,
            _options(const [
              MockKycText.kycDocumentPassport,
              MockKycText.kycDocumentLicense,
              MockKycText.kycDocumentNin,
            ]),
            placeholder: MockKycText.kycDocumentTypePlaceholder,
          ),
        ],
      ),
      KycPage(
        title: MockKycText.kycNinTitle,
        body: MockKycText.kycNinBody,
        shownWhen: const KycCondition(documentTypeId, MockKycText.kycDocumentNin),
        fields: [_text(documentNumberId, MockKycText.kycNinLabel, placeholder: MockKycText.kycNinPlaceholder)],
      ),
      // TODO(design): N70 the passport and driver license number pages are not drawn
      _documentPage(
        MockKycText.kycPassportTitle,
        MockKycText.kycPassportLabel,
        MockKycText.kycDocumentBody,
        MockKycText.kycDocumentPassport,
      ),
      _documentPage(
        MockKycText.kycLicenseTitle,
        MockKycText.kycLicenseLabel,
        MockKycText.kycDocumentBody,
        MockKycText.kycDocumentLicense,
      ),
    ],
  );

  static final KycFormSpec _address = KycFormSpec(
    kind: KycLevelKind.address,
    pages: [
      KycPage(
        title: MockKycText.kycAddressTitle,
        fields: [
          _country(),
          _text('houseNumber', MockKycText.kycHouseNumber, placeholder: MockKycText.kycHouseNumber),
          _text('street', MockKycText.kycStreetName, placeholder: MockKycText.kycStreetName),
          _text('city', MockKycText.kycCity, placeholder: MockKycText.kycCity),
          _text('state', MockKycText.kycState, placeholder: MockKycText.kycState),
          _text('postalCode', MockKycText.kycPostalCode, placeholder: MockKycText.kycPostalCode),
          // TODO(design): N71 the Proof of address type sheet is not drawn, these options are a stand in
          _single(
            proofTypeId,
            MockKycText.kycProofType,
            MockKycText.kycProofSheet,
            _options(const [
              MockKycText.kycProofUtilityBill,
              MockKycText.kycProofBankStatement,
              MockKycText.kycProofTenancy,
            ]),
            placeholder: MockKycText.kycProofTypePlaceholder,
          ),
          const KycField(
            id: proofFileId,
            label: MockKycText.kycProofUpload,
            kind: KycFieldKind.upload,
            labelFromField: proofTypeId,
          ),
        ],
      ),
    ],
  );

  static final KycFormSpec _dueDiligence = KycFormSpec(
    kind: KycLevelKind.dueDiligence,
    showsProgress: true,
    pages: [
      KycPage(
        title: MockKycText.kycEmploymentTitle,
        fields: [
          _single(
            'employmentStatus',
            MockKycText.kycEmploymentStatus,
            MockKycText.kycEmploymentStatusSheet,
            _options(MockKycText.kycEmploymentStatuses),
          ),
          _text('occupation', MockKycText.kycOccupation, placeholder: MockKycText.kycOccupationPlaceholder),
          _text('employer', MockKycText.kycEmployer),
          _single(
            'monthlyIncome',
            MockKycText.kycMonthlyIncome,
            MockKycText.kycMonthlyIncomeSheet,
            _options(MockKycText.kycMonthlyIncomes),
            placeholder: MockKycText.kycMonthlyIncomePlaceholder,
          ),
        ],
      ),
      KycPage(
        title: MockKycText.kycFundsTitle,
        fields: [
          _multi(
            'fundsSource',
            MockKycText.kycFundsSource,
            MockKycText.kycFundsSourceSheet,
            MockKycText.kycFundsSources,
          ),
          // TODO(design): N53 Other (please specify) opens no text input
          _multi(
            'fundsReceive',
            MockKycText.kycFundsReceive,
            MockKycText.kycFundsReceiveSheet,
            MockKycText.kycFundsReceiveMethods,
          ),
          _yesNo('fundsOwnAccounts', MockKycText.kycFundsOwnAccounts),
        ],
      ),
      KycPage(
        title: MockKycText.kycWealthTitle,
        fields: [
          _multi(
            'wealthSource',
            MockKycText.kycWealthSource,
            MockKycText.kycWealthSourceSheet,
            MockKycText.kycWealthSources,
          ),
          _single(
            'wealthYears',
            MockKycText.kycWealthYears,
            MockKycText.kycWealthYearsSheet,
            _options(MockKycText.kycWealthYearsOptions),
          ),
        ],
      ),
      KycPage(
        title: MockKycText.kycUseTitle,
        fields: [
          _multi('usePurpose', MockKycText.kycUsePurpose, MockKycText.kycUsePurposeSheet, MockKycText.kycUsePurposes),
          _single('useCountries', MockKycText.kycUseCountries, MockKycText.kycCountrySheet, countries),
          _single(
            'useVolume',
            MockKycText.kycUseVolume,
            MockKycText.kycUseVolumeSheet,
            _options(MockKycText.kycUseVolumes),
          ),
          _single(
            'useFrequency',
            MockKycText.kycUseFrequency,
            MockKycText.kycUseFrequencySheet,
            _options(MockKycText.kycUseFrequencies),
          ),
        ],
      ),
      KycPage(
        title: MockKycText.kycRecipientTitle,
        fields: [
          _multi(
            'recipientWho',
            MockKycText.kycRecipientWho,
            MockKycText.kycRecipientWhoSheet,
            MockKycText.kycRecipientWhoOptions,
          ),
          _yesNo('recipientForOthers', MockKycText.kycRecipientForOthers),
          _yesNo('recipientFromOthers', MockKycText.kycRecipientFromOthers),
        ],
      ),
      KycPage(
        title: MockKycText.kycPepTitle,
        fields: [
          _yesNo('pepPosition', MockKycText.kycPepPosition),
          _yesNo('pepAssociate', MockKycText.kycPepAssociate),
        ],
      ),
      KycPage(
        title: MockKycText.kycDeclarationsTitle,
        actionLabel: MockKycText.kycSubmit,
        fields: [
          KycField(
            id: declarationsId,
            label: '',
            kind: KycFieldKind.checklist,
            options: _options(MockKycText.kycDeclarations),
          ),
        ],
      ),
    ],
  );
}
