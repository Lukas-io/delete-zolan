enum PaymentChannel {
  bank('Bank transfer'),
  alipay('Alipay'),
  wechat('WeChat Pay'),
  crypto('Crypto wallet');

  const PaymentChannel(this.label);

  final String label;

  String get code => name;

  static PaymentChannel fromCode(String? code) {
    return PaymentChannel.values.firstWhere(
      (channel) => channel.name == code,
      orElse: () => PaymentChannel.bank,
    );
  }
}
