import 'package:zolan/model/common/currency.dart';

abstract final class ZlSendSource {
  static Currency? _preferred;

  static void prefer(Currency? currency) => _preferred = currency;

  static void clear() => _preferred = null;

  static Currency take() {
    final currency = _preferred ?? CurrencyDirectory.primary!;
    clear();
    return currency;
  }
}
