import 'package:flutter/widgets.dart';

enum WalletArtKind {
  bank('assets/images/wallet/wallet_bank.png', 200, 133),
  success('assets/images/wallet/wallet_success.png', 119, 120),
  verify('assets/images/wallet/wallet_verify.png', 120, 110),
  convert('assets/images/wallet/wallet_convert.png', 160, 160);

  const WalletArtKind(this.asset, this.width, this.height);

  final String asset;
  final double width;
  final double height;
}

class WalletArt extends StatelessWidget {
  const WalletArt(this.kind, {super.key});

  final WalletArtKind kind;

  @override
  Widget build(BuildContext context) {
    return Image.asset(kind.asset, width: kind.width, height: kind.height, fit: BoxFit.contain, excludeFromSemantics: true);
  }
}
