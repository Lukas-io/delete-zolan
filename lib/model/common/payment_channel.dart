enum PaymentChannel {
  bank,
  alipay,
  wechat,
  crypto;

  String get code => name;

  static PaymentChannel fromCode(String? code) {
    return PaymentChannel.values.firstWhere((channel) => channel.name == code, orElse: () => PaymentChannel.bank);
  }
}
