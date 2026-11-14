import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/model/payment/payout_currency.dart';

abstract final class PaymentDirectory {
  static const List<String> accountTypes = [
    PaymentCopy.savings,
    PaymentCopy.checking,
  ];

  static const Map<PayoutCurrency, List<String>> _banks = {
    PayoutCurrency.cny: [
      'Bank of China',
      'Bank of Shanghai',
      'Bank of East Asia (China)',
      'UBS',
    ],
    PayoutCurrency.ngn: [
      'GTBank',
      'Access Bank',
      'Zenith Bank',
      'UBA',
      'First Bank',
      'Kuda Bank',
    ],
    PayoutCurrency.usd: ['Chase', 'Bank of America', 'Wells Fargo', 'Citibank'],
    PayoutCurrency.ghs: [
      'GCB Bank',
      'Ecobank Ghana',
      'Stanbic Bank Ghana',
      'Fidelity Bank Ghana',
    ],
    PayoutCurrency.kes: [
      'KCB Bank',
      'Equity Bank',
      'Co-operative Bank',
      'Absa Kenya',
    ],
    PayoutCurrency.zar: ['Standard Bank', 'FNB', 'Absa', 'Nedbank'],
  };

  static const List<String> _holderNames = [
    'Alia Supplier',
    'Chen Wei Trading',
    'Amara Okafor',
    'Kwame Mensah',
    'Wanjiru Kamau',
    'Thabo Nkosi',
  ];

  static List<String> banksIn(PayoutCurrency currency) =>
      _banks[currency] ?? const [];

  static String holderFor(String accountNumber) {
    final seed = accountNumber.codeUnits.fold<int>(
      0,
      (sum, unit) => sum + unit,
    );
    return _holderNames[seed % _holderNames.length];
  }

  static const String mockQrId = '334848383';
}
