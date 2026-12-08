import 'package:zolan/core/copy/kyc_copy.dart';
import 'package:zolan/model/kyc/kyc_form.dart';
import 'package:zolan/model/kyc/kyc_level.dart';

// TODO(api): GAPS S19 the forms, option lists and page order come from the server
abstract final class MockKycForms {
  static const String documentTypeId = 'documentType';
  static const String documentNumberId = 'documentNumber';
  static const String proofTypeId = 'proofType';
  static const String proofFileId = 'proofFile';
  static const String declarationsId = 'declarations';
  static const String nigeria = 'Nigeria';

  // TODO(design): N52 the Nationality sheet draws business types instead of countries, this list is a stand in
  static const List<KycOption> countries = [
    KycOption(nigeria, flagAsset: 'assets/flags/ngn.svg'),
    KycOption('Ghana', flagAsset: 'assets/flags/ghs.svg'),
    KycOption('Kenya', flagAsset: 'assets/flags/kes.svg'),
    KycOption('South Africa', flagAsset: 'assets/flags/zar.svg'),
    KycOption('United States', flagAsset: 'assets/flags/usd.svg'),
    KycOption('United Kingdom', flagAsset: 'assets/flags/gbp.svg'),
    KycOption('China', flagAsset: 'assets/flags/cny.svg'),
    KycOption('India', flagAsset: 'assets/flags/globe.svg'),
    KycOption('Hong Kong', flagAsset: 'assets/flags/globe.svg'),
  ];

  static KycFormSpec of(KycLevelKind kind) => switch (kind) {
    KycLevelKind.identity => _identity,
    KycLevelKind.address => _address,
    KycLevelKind.dueDiligence => _dueDiligence,
  };

  static List<KycOption> _options(List<String> labels) => [for (final label in labels) KycOption(label)];

  static KycField _text(String id, String label, {String placeholder = KycCopy.enter}) {
    return KycField(id: id, label: label, kind: KycFieldKind.text, placeholder: placeholder);
  }

  static KycField _single(String id, String label, String sheet, List<KycOption> options, {String? placeholder}) {
    return KycField(
      id: id,
      label: label,
      kind: KycFieldKind.single,
      sheetTitle: sheet,
      options: options,
      placeholder: placeholder ?? KycCopy.select,
    );
  }

  static KycField _multi(String id, String label, String sheet, List<String> options) {
    return KycField(
      id: id,
      label: label,
      kind: KycFieldKind.multi,
      sheetTitle: sheet,
      options: _options(options),
      placeholder: KycCopy.select,
    );
  }

  static KycField _yesNo(String id, String label) => KycField(id: id, label: label, kind: KycFieldKind.yesNo);

  static KycPage _documentPage(String title, String label, String body, String documentLabel) {
    return KycPage(
      title: title,
      body: body,
      shownWhen: KycCondition(documentTypeId, documentLabel),
      fields: [_text(documentNumberId, label, placeholder: KycCopy.documentNumberPlaceholder)],
    );
  }

  static final KycFormSpec _identity = KycFormSpec(
    kind: KycLevelKind.identity,
    pages: [
      KycPage(
        title: KycCopy.identityTitle,
        fields: [
          KycField(
            id: 'country',
            label: KycCopy.country,
            kind: KycFieldKind.single,
            sheetTitle: KycCopy.nationalitySheet,
            options: countries,
            initial: nigeria,
          ),
          // TODO(design): N62 the frame labels this field Country
          _single(
            documentTypeId,
            KycCopy.documentType,
            KycCopy.documentSheet,
            _options(const [KycCopy.documentPassport, KycCopy.documentLicense, KycCopy.documentNin]),
            placeholder: KycCopy.documentTypePlaceholder,
          ),
        ],
      ),
      KycPage(
        title: KycCopy.ninTitle,
        body: KycCopy.ninBody,
        shownWhen: const KycCondition(documentTypeId, KycCopy.documentNin),
        fields: [_text(documentNumberId, KycCopy.ninLabel, placeholder: KycCopy.ninPlaceholder)],
      ),
      // TODO(design): N60 the passport and driver license number pages are not drawn
      _documentPage(KycCopy.passportTitle, KycCopy.passportLabel, KycCopy.documentBody, KycCopy.documentPassport),
      _documentPage(KycCopy.licenseTitle, KycCopy.licenseLabel, KycCopy.documentBody, KycCopy.documentLicense),
    ],
  );

  static final KycFormSpec _address = KycFormSpec(
    kind: KycLevelKind.address,
    pages: [
      KycPage(
        title: KycCopy.addressTitle,
        fields: [
          KycField(
            id: 'country',
            label: KycCopy.country,
            kind: KycFieldKind.single,
            sheetTitle: KycCopy.nationalitySheet,
            options: countries,
            initial: nigeria,
          ),
          _text('houseNumber', KycCopy.houseNumber, placeholder: KycCopy.houseNumber),
          _text('street', KycCopy.streetName, placeholder: KycCopy.streetName),
          _text('city', KycCopy.city, placeholder: KycCopy.city),
          _text('state', KycCopy.state, placeholder: KycCopy.state),
          _text('postalCode', KycCopy.postalCode, placeholder: KycCopy.postalCode),
          // TODO(design): N61 the Proof of address type sheet is not drawn, these options are a stand in
          _single(
            proofTypeId,
            KycCopy.proofType,
            KycCopy.proofSheet,
            _options(const [KycCopy.proofUtilityBill, KycCopy.proofBankStatement, KycCopy.proofTenancy]),
            placeholder: KycCopy.proofTypePlaceholder,
          ),
          const KycField(
            id: proofFileId,
            label: KycCopy.proofUpload,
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
        title: KycCopy.employmentTitle,
        fields: [
          _single(
            'employmentStatus',
            KycCopy.employmentStatus,
            KycCopy.employmentStatusSheet,
            _options(KycCopy.employmentStatuses),
          ),
          _text('occupation', KycCopy.occupation, placeholder: KycCopy.occupationPlaceholder),
          _text('employer', KycCopy.employer),
          _single(
            'monthlyIncome',
            KycCopy.monthlyIncome,
            KycCopy.monthlyIncomeSheet,
            _options(KycCopy.monthlyIncomes),
            placeholder: KycCopy.monthlyIncomePlaceholder,
          ),
        ],
      ),
      KycPage(
        title: KycCopy.fundsTitle,
        fields: [
          _multi('fundsSource', KycCopy.fundsSource, KycCopy.fundsSourceSheet, KycCopy.fundsSources),
          // TODO(design): N53 Other (please specify) opens no text input
          _multi('fundsReceive', KycCopy.fundsReceive, KycCopy.fundsReceiveSheet, KycCopy.fundsReceiveMethods),
          _yesNo('fundsOwnAccounts', KycCopy.fundsOwnAccounts),
        ],
      ),
      KycPage(
        title: KycCopy.wealthTitle,
        fields: [
          _multi('wealthSource', KycCopy.wealthSource, KycCopy.wealthSourceSheet, KycCopy.wealthSources),
          _single(
            'wealthYears',
            KycCopy.wealthYears,
            KycCopy.wealthYearsSheet,
            _options(KycCopy.wealthYearsOptions),
          ),
        ],
      ),
      KycPage(
        title: KycCopy.useTitle,
        fields: [
          _single('usePurpose', KycCopy.usePurpose, KycCopy.usePurposeSheet, _options(KycCopy.usePurposes)),
          _single('useCountries', KycCopy.useCountries, KycCopy.nationalitySheet, countries),
          _single('useVolume', KycCopy.useVolume, KycCopy.useVolumeSheet, _options(KycCopy.useVolumes)),
          _single(
            'useFrequency',
            KycCopy.useFrequency,
            KycCopy.useFrequencySheet,
            _options(KycCopy.useFrequencies),
          ),
        ],
      ),
      KycPage(
        title: KycCopy.pepTitle,
        fields: [_yesNo('pepPosition', KycCopy.pepPosition), _yesNo('pepAssociate', KycCopy.pepAssociate)],
      ),
      KycPage(
        title: KycCopy.declarationsTitle,
        actionLabel: KycCopy.submit,
        fields: [
          KycField(
            id: declarationsId,
            label: '',
            kind: KycFieldKind.checklist,
            options: _options(KycCopy.declarations),
          ),
        ],
      ),
    ],
  );
}
