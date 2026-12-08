import 'package:zolan/core/data/mock_crypto_networks.dart';
import 'package:zolan/core/data/mock_messages.dart';
import 'package:zolan/core/validation/zl_input_rule.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/model/payment/payment_catalog.dart';
import 'package:zolan/model/payment/payout_currency.dart';

abstract final class MockPaymentCatalog {
  static const List<PaymentChannel> channels = [PaymentChannel.bank, PaymentChannel.alipay, PaymentChannel.wechat];

  // TODO(design) N35: no flag drawn for India and Hong Kong, the globe stands in
  static const PayoutCurrency ngn = PayoutCurrency(
    code: 'NGN',
    name: 'Nigerian Naira',
    symbol: '₦',
    country: 'Nigeria',
    flagAsset: 'assets/flags/ngn.svg',
    settlementCode: 'NGN',
    decimals: 2,
  );

  static const PayoutCurrency usd = PayoutCurrency(
    code: 'USD',
    name: 'United States Dollar',
    symbol: r'$',
    country: 'United States of America',
    flagAsset: 'assets/flags/usd.svg',
    settlementCode: 'USD',
    decimals: 2,
  );

  static const PayoutCurrency eur = PayoutCurrency(
    code: 'EUR',
    name: 'Euro',
    symbol: '€',
    country: 'Europe',
    flagAsset: 'assets/flags/eur.svg',
    settlementCode: 'EUR',
    decimals: 2,
  );

  static const PayoutCurrency gbp = PayoutCurrency(
    code: 'GBP',
    name: 'British Pound',
    symbol: '£',
    country: 'United Kingdom',
    flagAsset: 'assets/flags/gbp.svg',
    settlementCode: 'GBP',
    decimals: 2,
  );

  static const PayoutCurrency cny = PayoutCurrency(
    code: 'CNY',
    name: 'Chinese Yuan',
    symbol: '¥',
    country: 'China',
    flagAsset: 'assets/flags/cny.svg',
    settlementCode: 'USD',
    decimals: 2,
  );

  static const PayoutCurrency inr = PayoutCurrency(
    code: 'INR',
    name: 'Indian Rupee',
    symbol: '₹',
    country: 'India',
    flagAsset: 'assets/flags/globe.svg',
    settlementCode: 'USD',
    decimals: 2,
  );

  static const PayoutCurrency hkd = PayoutCurrency(
    code: 'HKD',
    name: 'Hong Kong Dollar',
    symbol: r'HK$',
    country: 'Hong Kong',
    flagAsset: 'assets/flags/globe.svg',
    settlementCode: 'USD',
    decimals: 2,
  );

  static const PayoutCurrency ghs = PayoutCurrency(
    code: 'GHS',
    name: 'Ghanaian Cedis',
    symbol: 'GH₵',
    country: 'Ghana',
    flagAsset: 'assets/flags/ghs.svg',
    settlementCode: 'USD',
    decimals: 2,
  );

  static const PayoutCurrency kes = PayoutCurrency(
    code: 'KES',
    name: 'Kenyan Shilling',
    symbol: 'KSh',
    country: 'Kenya',
    flagAsset: 'assets/flags/kes.svg',
    settlementCode: 'USD',
    decimals: 2,
  );

  static const PayoutCurrency zar = PayoutCurrency(
    code: 'ZAR',
    name: 'South African Rand',
    symbol: 'R',
    country: 'South Africa',
    flagAsset: 'assets/flags/zar.svg',
    settlementCode: 'USD',
    decimals: 2,
  );

  static const PayoutCurrency usdc = PayoutCurrency(
    code: 'USDC',
    name: 'USDC',
    symbol: r'$',
    country: 'Stablecoin',
    flagAsset: 'assets/flags/usdc.svg',
    settlementCode: 'USDC',
    decimals: 6,
    isStablecoin: true,
  );

  static const PayoutCurrency usdt = PayoutCurrency(
    code: 'USDT',
    name: 'Tether',
    symbol: r'$',
    country: 'Stablecoin',
    flagAsset: 'assets/flags/usdt.svg',
    settlementCode: 'USDT',
    decimals: 6,
    isStablecoin: true,
  );

  static const List<PayoutCurrency> payoutCurrencies = [ngn, usd, eur, gbp, cny, inr, hkd, ghs, kes, zar, usdc, usdt];

  static const Map<PaymentChannel, String> defaultPayoutCodes = {
    PaymentChannel.bank: 'NGN',
    PaymentChannel.alipay: 'CNY',
    PaymentChannel.wechat: 'CNY',
    PaymentChannel.crypto: 'CNY',
  };

  static const ZlInputRule walletIdRule = ZlInputRule(
    pattern: r'^\S{3,64}$',
    message: MockMessages.paymentSafetyCnyWalletInvalid,
  );

  static const ZlInputRule nuban = ZlInputRule(
    pattern: r'^\d{10}$',
    message: MockMessages.paymentSafetyNubanInvalid,
    minLength: 10,
    maxLength: 10,
  );

  static const ZlInputRule _cnyAccount = ZlInputRule(
    pattern: r'^\d{12,19}$',
    message: MockMessages.paymentSafetyCnyAccountInvalid,
    minLength: 12,
    maxLength: 19,
  );

  static const List<String> withdrawBanks = [
    'Access Bank',
    'Alat by Wema',
    'Citibank Nigeria',
    'First City Monument Bank (FCMB)',
    'Jaiz Bank',
    'Providus Bank',
    'Lotus Bank',
    'United Bank for Africa (UBA)',
    'Zenith Bank',
  ];

  static const Map<CorridorGroup, List<PayoutCurrency>> groups = {
    CorridorGroup.popular: [ngn, usd],
    CorridorGroup.stablecoin: [usdc, usdt],
    CorridorGroup.global: [usd, eur, gbp],
    CorridorGroup.asia: [cny, inr, hkd],
    CorridorGroup.africa: [ngn, ghs, kes, zar],
  };

  static const List<PayoutCurrency> walletCurrencies = [cny];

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

  static const Map<String, CorridorSpec> specs = {
    'NGN': CorridorSpec(kind: CorridorKind.bank, fields: _bankFields, accountNumberRule: nuban),
    'CNY': CorridorSpec(kind: CorridorKind.bank, fields: _bankFields, accountNumberRule: _cnyAccount),
    'USD': CorridorSpec(kind: CorridorKind.unitedStates, fields: _unitedStatesFields),
    'EUR': CorridorSpec(
      kind: CorridorKind.euro,
      fields: _euroLead,
      fieldsByRecipientType: {
        MockMessages.paymentIndividual: [RecipientField.firstName, RecipientField.lastName],
        MockMessages.paymentCorporate: [RecipientField.accountName],
      },
    ),
    'ZAR': CorridorSpec(kind: CorridorKind.southAfrica, fields: _southAfricaFields),
    'KES': CorridorSpec(kind: CorridorKind.mobileMoney, fields: _mobileMoneyFields),
    'GHS': CorridorSpec(kind: CorridorKind.ghana, fields: _ghanaFields),
    'INR': CorridorSpec(kind: CorridorKind.india, fields: _indiaFields),
    'HKD': CorridorSpec(kind: CorridorKind.hongKong, fields: _hongKongFields),
    'USDC': CorridorSpec(kind: CorridorKind.stablecoin, fields: _stablecoinFields),
    'USDT': CorridorSpec(kind: CorridorKind.stablecoin, fields: _stablecoinFields),
  };

  static const CorridorSpec fallbackSpec = CorridorSpec(kind: CorridorKind.bank, fields: _bankFields);

  static const Map<CorridorKind, List<String>> accountTypes = {
    CorridorKind.bank: [MockMessages.paymentSavings, MockMessages.paymentChecking],
    CorridorKind.unitedStates: [MockMessages.paymentChecking, MockMessages.paymentCurrent, MockMessages.paymentSavings],
    CorridorKind.southAfrica: [MockMessages.paymentChecking, MockMessages.paymentSavings],
    CorridorKind.ghana: [MockMessages.paymentChecking, MockMessages.paymentSavings],
  };

  static const Map<CorridorKind, List<String>> networks = {
    CorridorKind.mobileMoney: ['MTN', 'M-Pesa', 'Airtel', 'Tigo'],
  };

  static const Map<RecipientField, List<String>> options = {
    RecipientField.recipientType: [MockMessages.paymentIndividual, MockMessages.paymentCorporate],
    RecipientField.paymentType: [MockMessages.paymentAch, MockMessages.paymentWireTransfer],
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
  static const Map<String, List<String>> banks = {
    'CNY': ['Bank of China', 'Bank of Shanghai', 'Bank of East Asia (China)', 'UBS'],
    'NGN': ['GTBank', 'Access Bank', 'Zenith Bank', 'UBA', 'First Bank', 'Kuda Bank'],
    'USD': ['Chase', 'Bank of America', 'Wells Fargo', 'Citibank'],
    'GHS': ['GCB Bank', 'Ecobank Ghana', 'Stanbic Bank Ghana', 'Fidelity Bank Ghana'],
    'KES': ['KCB Bank', 'Equity Bank', 'Co-operative Bank', 'Absa Kenya'],
    'ZAR': ['Standard Bank', 'FNB', 'Absa', 'Nedbank'],
    'EUR': ['Deutsche Bank', 'BNP Paribas', 'ING', 'Santander'],
    'INR': ['State Bank of India', 'HDFC Bank', 'ICICI Bank', 'Axis Bank'],
    'HKD': ['HSBC', 'Hang Seng Bank', 'Bank of China (Hong Kong)', 'Standard Chartered'],
  };

  static const PaymentCatalog catalog = PaymentCatalog(
    channels: channels,
    payoutCurrencies: payoutCurrencies,
    defaultPayoutCodes: defaultPayoutCodes,
    groups: groups,
    walletCurrencies: walletCurrencies,
    walletFields: walletFields,
    walletIdRule: walletIdRule,
    cryptoNetworks: MockCryptoNetworks.payout,
    specs: specs,
    fallbackSpec: fallbackSpec,
    accountTypes: accountTypes,
    networks: networks,
    options: options,
    banks: banks,
  );
}
