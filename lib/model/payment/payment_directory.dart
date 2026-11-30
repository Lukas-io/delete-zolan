import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/model/payment/payout_currency.dart';

abstract final class PaymentDirectory {
  static const List<String> accountTypes = [PaymentCopy.savings, PaymentCopy.checking];

  static const List<String> recipientTypes = [PaymentCopy.individual, PaymentCopy.corporate];

  static const List<String> paymentTypes = [PaymentCopy.ach, PaymentCopy.wireTransfer];

  static const List<String> mobileMoneyNetworks = ['MTN', 'M-Pesa', 'Airtel', 'Tigo'];

  // TODO(design) N64: the stablecoin Network sheet draws only two rows, the full network list is not drawn
  static const List<String> stablecoinNetworks = ['Binance Smart Chain (BEP-20)', 'Solana'];

  static const List<String> euroCountries = [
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

  // TODO(design) N63: the US state field has a chevron but no sheet is drawn
  static const List<String> usStates = [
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

  static List<String> accountTypesOf(CorridorKind kind) {
    return switch (kind) {
      CorridorKind.unitedStates => const [PaymentCopy.checking, PaymentCopy.current, PaymentCopy.savings],
      CorridorKind.southAfrica || CorridorKind.ghana => const [PaymentCopy.checking, PaymentCopy.savings],
      _ => accountTypes,
    };
  }

  // TODO(design) N64: the Bank name sheets of US, India and Hong Kong repeat the ACH and Wire transfer rows, bank lists are mock
  static const Map<PayoutCurrency, List<String>> _banks = {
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

  static const List<String> _holderNames = [
    'Alia Supplier',
    'Chen Wei Trading',
    'Amara Okafor',
    'Kwame Mensah',
    'Wanjiru Kamau',
    'Thabo Nkosi',
  ];

  static List<String> banksIn(PayoutCurrency currency) => _banks[currency] ?? const [];

  static String holderFor(String accountNumber) {
    final seed = accountNumber.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
    return _holderNames[seed % _holderNames.length];
  }

  static const String mockQrId = '334848383';
}
