import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/model/payment/payment_catalog.dart';
import 'package:zolan/model/payment/payout_currency.dart';

abstract final class MockPaymentCatalog {
  static const List<PaymentChannel> channels = [PaymentChannel.bank, PaymentChannel.alipay, PaymentChannel.wechat];

  static const Map<CorridorGroup, List<PayoutCurrency>> groups = {
    CorridorGroup.popular: [PayoutCurrency.ngn, PayoutCurrency.usd],
    CorridorGroup.stablecoin: [PayoutCurrency.usdc, PayoutCurrency.usdt],
    CorridorGroup.global: [PayoutCurrency.usd, PayoutCurrency.eur, PayoutCurrency.gbp],
    CorridorGroup.asia: [PayoutCurrency.cny, PayoutCurrency.inr, PayoutCurrency.hkd],
    CorridorGroup.africa: [PayoutCurrency.ngn, PayoutCurrency.ghs, PayoutCurrency.kes, PayoutCurrency.zar],
  };

  static const List<PayoutCurrency> walletCurrencies = [PayoutCurrency.cny];

  static const List<RecipientField> _bankFields = [
    RecipientField.country,
    RecipientField.bankName,
    RecipientField.accountType,
    RecipientField.accountNumber,
    RecipientField.accountName,
  ];

  static const List<RecipientField> walletFields = [
    RecipientField.country,
    RecipientField.walletId,
    RecipientField.accountName,
  ];

  // TODO(design) N41: the US form draws both First and Last name and a Recipient name, one of the two is probably a leftover
  static const List<RecipientField> _unitedStatesFields = [
    RecipientField.country,
    RecipientField.recipientType,
    RecipientField.paymentType,
    RecipientField.routingNumber,
    RecipientField.bankName,
    RecipientField.accountNumber,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.accountType,
    RecipientField.recipientName,
    RecipientField.address,
    RecipientField.city,
    RecipientField.state,
    RecipientField.zip,
  ];

  static const List<RecipientField> _euroLead = [
    RecipientField.country,
    RecipientField.recipientType,
    RecipientField.iban,
    RecipientField.bankName,
  ];

  static const List<RecipientField> _southAfricaFields = [
    RecipientField.country,
    RecipientField.bankName,
    RecipientField.accountType,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.accountNumber,
    RecipientField.phone,
  ];

  // TODO(design) N45: the Mobile money frame shows Senegal but no country sheet or country list is drawn
  static const List<RecipientField> _mobileMoneyFields = [
    RecipientField.country,
    RecipientField.network,
    RecipientField.phone,
    RecipientField.firstName,
    RecipientField.lastName,
  ];

  // TODO(design) N40: the Ghana frame labels two selects Recipient type, the second is read as Account type (its sheet)
  static const List<RecipientField> _ghanaFields = [
    RecipientField.country,
    RecipientField.bankName,
    RecipientField.recipientType,
    RecipientField.accountType,
    RecipientField.accountNumber,
    RecipientField.firstName,
    RecipientField.lastName,
  ];

  static const List<RecipientField> _indiaFields = [
    RecipientField.country,
    RecipientField.recipientType,
    RecipientField.ifsc,
    RecipientField.bankName,
    RecipientField.accountNumber,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.recipientName,
    RecipientField.address,
  ];

  static const List<RecipientField> _hongKongFields = [
    RecipientField.country,
    RecipientField.recipientType,
    RecipientField.bankCode,
    RecipientField.bankName,
    RecipientField.accountNumber,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.recipientName,
    RecipientField.address,
  ];

  static const List<RecipientField> _stablecoinFields = [
    RecipientField.currency,
    RecipientField.network,
    RecipientField.walletAddress,
  ];

  static const Map<PayoutCurrency, CorridorSpec> specs = {
    PayoutCurrency.usd: CorridorSpec(kind: CorridorKind.unitedStates, fields: _unitedStatesFields),
    PayoutCurrency.eur: CorridorSpec(
      kind: CorridorKind.euro,
      fields: _euroLead,
      fieldsByRecipientType: {
        PaymentCopy.individual: [RecipientField.firstName, RecipientField.lastName],
        PaymentCopy.corporate: [RecipientField.accountName],
      },
    ),
    PayoutCurrency.zar: CorridorSpec(kind: CorridorKind.southAfrica, fields: _southAfricaFields),
    PayoutCurrency.kes: CorridorSpec(kind: CorridorKind.mobileMoney, fields: _mobileMoneyFields),
    PayoutCurrency.ghs: CorridorSpec(kind: CorridorKind.ghana, fields: _ghanaFields),
    PayoutCurrency.inr: CorridorSpec(kind: CorridorKind.india, fields: _indiaFields),
    PayoutCurrency.hkd: CorridorSpec(kind: CorridorKind.hongKong, fields: _hongKongFields),
    PayoutCurrency.usdc: CorridorSpec(kind: CorridorKind.stablecoin, fields: _stablecoinFields),
    PayoutCurrency.usdt: CorridorSpec(kind: CorridorKind.stablecoin, fields: _stablecoinFields),
  };

  static const CorridorSpec fallbackSpec = CorridorSpec(kind: CorridorKind.bank, fields: _bankFields);

  static const Map<CorridorKind, List<String>> accountTypes = {
    CorridorKind.bank: [PaymentCopy.savings, PaymentCopy.checking],
    CorridorKind.unitedStates: [PaymentCopy.checking, PaymentCopy.current, PaymentCopy.savings],
    CorridorKind.southAfrica: [PaymentCopy.checking, PaymentCopy.savings],
    CorridorKind.ghana: [PaymentCopy.checking, PaymentCopy.savings],
  };

  static const Map<CorridorKind, List<String>> networks = {
    CorridorKind.mobileMoney: ['MTN', 'M-Pesa', 'Airtel', 'Tigo'],
    // TODO(design) N43: the stablecoin Network sheet draws only two rows, the full network list is not drawn
    CorridorKind.stablecoin: ['Binance Smart Chain (BEP-20)', 'Solana'],
  };

  static const Map<RecipientField, List<String>> options = {
    RecipientField.recipientType: [PaymentCopy.individual, PaymentCopy.corporate],
    RecipientField.paymentType: [PaymentCopy.ach, PaymentCopy.wireTransfer],
    RecipientField.country: _euroCountries,
    RecipientField.state: _usStates,
  };

  static const List<String> _euroCountries = [
    'Andorra',
    'Austria',
    'Bulgaria',
    'Belgium',
    'Croatia',
    'Cyprus',
    'Czechia',
    'Denmark',
    'Estonia',
    'Finland',
    'France',
    'Germany',
    'Greece',
    'Ireland',
    'Italy',
    'Latvia',
    'Lithuania',
    'Luxembourg',
    'Malta',
    'Netherlands',
    'Portugal',
    'Slovakia',
    'Slovenia',
    'Spain',
  ];

  // TODO(design) N42: the US state field has a chevron but no sheet is drawn
  static const List<String> _usStates = [
    'Alabama',
    'Alaska',
    'Arizona',
    'Arkansas',
    'California',
    'Colorado',
    'Connecticut',
    'Delaware',
    'Florida',
    'Georgia',
    'Hawaii',
    'Idaho',
    'Illinois',
    'Indiana',
    'Iowa',
    'Kansas',
    'Kentucky',
    'Louisiana',
    'Maine',
    'Maryland',
    'Massachusetts',
    'Michigan',
    'Minnesota',
    'Mississippi',
    'Missouri',
    'Montana',
    'Nebraska',
    'Nevada',
    'New Hampshire',
    'New Jersey',
    'New Mexico',
    'New York',
    'North Carolina',
    'North Dakota',
    'Ohio',
    'Oklahoma',
    'Oregon',
    'Pennsylvania',
    'Rhode Island',
    'South Carolina',
    'South Dakota',
    'Tennessee',
    'Texas',
    'Utah',
    'Vermont',
    'Virginia',
    'Washington',
    'West Virginia',
    'Wisconsin',
    'Wyoming',
  ];

  // TODO(design) N43: the Bank name sheets of US, India and Hong Kong repeat the ACH and Wire transfer rows, bank lists are mock
  static const Map<PayoutCurrency, List<String>> banks = {
    PayoutCurrency.cny: ['Bank of China', 'Bank of Shanghai', 'Bank of East Asia (China)', 'UBS'],
    PayoutCurrency.ngn: ['GTBank', 'Access Bank', 'Zenith Bank', 'UBA', 'First Bank', 'Kuda Bank'],
    PayoutCurrency.usd: ['Chase', 'Bank of America', 'Wells Fargo', 'Citibank'],
    PayoutCurrency.ghs: ['GCB Bank', 'Ecobank Ghana', 'Stanbic Bank Ghana', 'Fidelity Bank Ghana'],
    PayoutCurrency.kes: ['KCB Bank', 'Equity Bank', 'Co-operative Bank', 'Absa Kenya'],
    PayoutCurrency.zar: ['Standard Bank', 'FNB', 'Absa', 'Nedbank'],
    PayoutCurrency.eur: ['Deutsche Bank', 'BNP Paribas', 'ING', 'Santander'],
    PayoutCurrency.inr: ['State Bank of India', 'HDFC Bank', 'ICICI Bank', 'Axis Bank'],
    PayoutCurrency.hkd: ['HSBC', 'Hang Seng Bank', 'Bank of China (Hong Kong)', 'Standard Chartered'],
  };

  static const PaymentCatalog catalog = PaymentCatalog(
    channels: channels,
    groups: groups,
    walletCurrencies: walletCurrencies,
    walletFields: walletFields,
    specs: specs,
    fallbackSpec: fallbackSpec,
    accountTypes: accountTypes,
    networks: networks,
    options: options,
    banks: banks,
  );
}
