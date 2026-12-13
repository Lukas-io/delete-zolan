import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/model/rates/rate_currency.dart';
import 'package:zolan/model/rates/rate_payout_option.dart';

abstract final class MockRates {
  // TODO(api): GAPS S69, fixed rate table, the server sends rates with every quote and preview
  static const Map<String, double> _usdPerUnit = {
    'NGN': 0.00065,
    'USD': 1.0,
    'GBP': 1.27,
    'EUR': 1.08,
    'USDT': 1.0,
    'USDC': 1.0,
    'CNY': 0.14,
    'GHS': 0.065,
    'KES': 0.0077,
    'ZAR': 0.055,
    'INR': 0.012,
    'HKD': 0.128,
  };

  static const List<RateCurrency> rateCurrencies = [
    RateCurrency(
      code: 'USD',
      symbol: r'$',
      country: 'United States',
      name: 'United States Dollar',
      region: RateRegion.global,
      flagAsset: 'assets/flags/usd.svg',
    ),
    RateCurrency(
      code: 'GBP',
      symbol: '£',
      country: 'United Kingdom',
      name: 'British Pounds',
      region: RateRegion.global,
      flagAsset: 'assets/flags/gbp.svg',
    ),
    RateCurrency(
      code: 'EUR',
      symbol: '€',
      country: 'Eurozone',
      name: 'Euro',
      region: RateRegion.global,
      flagAsset: 'assets/flags/eur.svg',
    ),
    RateCurrency(
      code: 'NGN',
      symbol: '₦',
      country: 'Nigeria',
      name: 'Nigerian Naira',
      region: RateRegion.africa,
      flagAsset: 'assets/flags/ngn.svg',
    ),
    RateCurrency(
      code: 'KES',
      symbol: 'KSh',
      country: 'Kenya',
      name: 'Kenyan Shilling',
      region: RateRegion.africa,
      flagAsset: 'assets/flags/kes.svg',
      isLive: false,
    ),
    RateCurrency(
      code: 'GHS',
      symbol: 'GH₵',
      country: 'Ghana',
      name: 'Ghanaian Cedis',
      region: RateRegion.africa,
      flagAsset: 'assets/flags/ghs.svg',
    ),
    RateCurrency(
      code: 'ZAR',
      symbol: 'R',
      country: 'South Africa',
      name: 'South African Rand',
      region: RateRegion.africa,
      flagAsset: 'assets/flags/zar.svg',
    ),
    RateCurrency(
      code: 'CNY',
      symbol: '¥',
      country: 'China',
      name: 'Chinese Yuan',
      region: RateRegion.asia,
      flagAsset: 'assets/flags/cny.svg',
    ),
    RateCurrency(
      code: 'HKD',
      symbol: r'HK$',
      country: 'Hong Kong',
      name: 'Hong Kong dollar',
      region: RateRegion.asia,
      flagAsset: 'assets/flags/globe.svg',
    ),
    RateCurrency(
      code: 'INR',
      symbol: '₹',
      country: 'India',
      name: 'India rupee',
      region: RateRegion.asia,
      flagAsset: 'assets/flags/globe.svg',
    ),
  ];

  // TODO(api): GAPS S60, the fee schedule per pay currency comes with the quote
  static const Map<String, double> _flatFeeByPayCode = {'NGN': 100, 'USD': 0.5, 'GBP': 0.4, 'EUR': 0.5, 'CNY': 3};
  static const double feePercent = 1;

  static const String defaultPayCode = 'NGN';
  static const String fallbackPayCode = 'USD';
  static const int recentLimit = 3;
  static const List<String> recentCodes = ['CNY', 'USD', 'GHS'];

  static const RatePayoutOption _bank = RatePayoutOption(channel: PaymentChannel.bank, label: 'Bank transfer');

  // TODO(api): GAPS S61, the payout methods each currency can receive
  static const Map<String, List<RatePayoutOption>> _payoutOptionsByCode = {
    'CNY': [
      _bank,
      RatePayoutOption(channel: PaymentChannel.alipay, label: 'Alipay'),
      RatePayoutOption(channel: PaymentChannel.wechat, label: 'WeChat Pay'),
    ],
  };

  static final Set<String> waitlistCodes = <String>{};

  static double flatFeeOf(String payCode) => _flatFeeByPayCode[payCode] ?? 0;

  static List<RatePayoutOption> payoutOptionsOf(String code) => _payoutOptionsByCode[code] ?? const [_bank];

  static double between(Currency from, Currency to) => betweenCodes(from.code, to.code);

  static double betweenCodes(String from, String to) => _usdPerUnit[from]! / _usdPerUnit[to]!;

  static double sendUnitsPerPayout(Currency send, PayoutCurrency payout) {
    return _usdPerUnit[payout.code]! / _usdPerUnit[send.code]!;
  }

  static double usdOf(Money value) => value.amount * _usdPerUnit[value.currency.code]!;

  static Money fromUsd(double usd, Currency currency) => Money(usd / _usdPerUnit[currency.code]!, currency);
}
