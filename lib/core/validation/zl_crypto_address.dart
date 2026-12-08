import 'package:zolan/core/copy/security_copy.dart';
import 'package:zolan/core/validation/zl_validation.dart';

enum ZlCryptoNetwork {
  tron,
  evm,
  solana,
  sui;

  static ZlCryptoNetwork? parse(String? declared) {
    final name = (declared ?? '').toLowerCase();
    if (name.contains('trc20') || name.contains('tron')) return ZlCryptoNetwork.tron;
    if (name.contains('sui')) return ZlCryptoNetwork.sui;
    if (name.contains('spl') || name.contains('solana')) return ZlCryptoNetwork.solana;
    final isEvm = ['erc20', 'ethereum', 'bep20', 'bnb', 'polygon'].any(name.contains);
    if (isEvm) return ZlCryptoNetwork.evm;
    return null;
  }
}

abstract final class ZlCryptoAddress {
  static final RegExp _tron = RegExp(r'^T[1-9A-HJ-NP-Za-km-z]{33}$');
  static final RegExp _solana = RegExp(r'^[1-9A-HJ-NP-Za-km-z]{32,44}$');
  static final RegExp _sui = RegExp(r'^0x[0-9a-fA-F]{64}$');
  static final RegExp _evm = RegExp(r'^0x[0-9a-fA-F]{40}$');

  static ZlValidation validate({required String address, required String? network}) {
    final parsed = ZlCryptoNetwork.parse(network);
    if (parsed == null) return const ZlValidation.invalid(SecurityCopy.addressNetworkUnknown);
    final matches = switch (parsed) {
      ZlCryptoNetwork.tron => _tron.hasMatch(address),
      ZlCryptoNetwork.evm => _evm.hasMatch(address),
      ZlCryptoNetwork.solana => _solana.hasMatch(address),
      ZlCryptoNetwork.sui => _sui.hasMatch(address),
    };
    return matches ? const ZlValidation.valid() : const ZlValidation.invalid(SecurityCopy.addressMismatch);
  }
}
