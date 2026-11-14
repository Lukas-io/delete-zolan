import 'package:zolan/design/widgets/zl_phone_field.dart';

abstract final class SignupCountries {
  static const ZlDialCode nigeria = ZlDialCode.nigeria;

  static const List<ZlDialCode> all = [
    nigeria,
    ZlDialCode('Ghana', '+233', 'assets/flags/ghs.svg'),
    ZlDialCode('South Africa', '+27', 'assets/flags/zar.svg'),
    ZlDialCode('Kenya', '+254', 'assets/flags/kes.svg'),
    ZlDialCode('United States of America', '+1', 'assets/flags/usd.svg'),
    ZlDialCode('China', '+86', 'assets/flags/cny.svg'),
  ];
}
