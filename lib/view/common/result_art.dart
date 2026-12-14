import 'package:flutter/material.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';

class ResultArt extends StatelessWidget {
  const ResultArt(this.asset, {super.key, this.size = ZlResultScreen.artSize});

  static const String check = 'assets/images/wallet/wallet_success.png';
  static const String convert = 'assets/images/wallet/wallet_convert.png';
  static const String padlock = 'assets/images/auth/signup_pin_created.png';

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(asset, width: size, height: size, excludeFromSemantics: true);
  }
}
