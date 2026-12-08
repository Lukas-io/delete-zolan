import 'package:zolan/model/common/payment_channel.dart';

abstract final class MockPayees {
  static const int saltLimit = 12;

  static const Map<PaymentChannel, String> sampleQrIds = {
    PaymentChannel.alipay: '334848383',
    PaymentChannel.wechat: 'Ebube23',
  };

  static const List<String> holderNames = [
    'Alia Supplier',
    'Chen Wei Trading',
    'Amara Okafor',
    'Kwame Mensah',
    'Wanjiru Kamau',
    'Thabo Nkosi',
  ];
}
