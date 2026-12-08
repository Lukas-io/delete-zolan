import 'package:zolan/core/data/mock_messages.dart';
import 'package:zolan/core/validation/zl_input_rule.dart';
import 'package:zolan/model/common/crypto_network.dart';

abstract final class MockCryptoNetworks {
  static const ZlInputRule _solanaAddress = ZlInputRule(
    pattern: r'^[1-9A-HJ-NP-Za-km-z]{32,44}$',
    message: MockMessages.securityAddressMismatch,
  );
  static const ZlInputRule _suiAddress = ZlInputRule(
    pattern: r'^0x[0-9a-fA-F]{64}$',
    message: MockMessages.securityAddressMismatch,
  );
  static const ZlInputRule _evmAddress = ZlInputRule(
    pattern: r'^0x[0-9a-fA-F]{40}$',
    message: MockMessages.securityAddressMismatch,
  );

  static const CryptoNetwork solana = CryptoNetwork(
    id: 'solana',
    name: 'Solana',
    label: 'Solana (SPL)',
    icon: 'solana',
    addressRule: _solanaAddress,
  );
  static const CryptoNetwork polygon = CryptoNetwork(
    id: 'polygon',
    name: 'Polygon',
    label: 'Polygon (ERC20)',
    icon: 'polygon',
    addressRule: _evmAddress,
  );
  static const CryptoNetwork ethereum = CryptoNetwork(
    id: 'ethereum',
    name: 'Ethereum',
    label: 'Ethereum (ERC20)',
    icon: 'ethereum',
    addressRule: _evmAddress,
  );
  static const CryptoNetwork base = CryptoNetwork(
    id: 'base',
    name: 'Base',
    label: 'Base (ERC20)',
    icon: 'base',
    addressRule: _evmAddress,
  );
  static const CryptoNetwork sui = CryptoNetwork(
    id: 'sui',
    name: 'Sui',
    label: 'Sui (SUI)',
    icon: 'sui',
    addressRule: _suiAddress,
  );
  static const CryptoNetwork bsc = CryptoNetwork(
    id: 'bsc',
    name: 'BNB Smart Chain',
    label: 'BNB Smart Chain (BEP20)',
    icon: 'bsc',
    addressRule: _evmAddress,
  );

  static const List<CryptoNetwork> deposit = [solana, polygon, ethereum, base, sui, bsc];

  // TODO(design) N43: the stablecoin Network sheet draws only two rows, the full network list is not drawn
  static const CryptoNetwork payoutBsc = CryptoNetwork(
    id: 'payout_bsc',
    name: 'Binance Smart Chain',
    label: 'Binance Smart Chain (BEP-20)',
    icon: 'bsc',
    addressRule: _evmAddress,
  );
  static const CryptoNetwork payoutSolana = CryptoNetwork(
    id: 'payout_solana',
    name: 'Solana',
    label: 'Solana',
    icon: 'solana',
    addressRule: _solanaAddress,
  );

  static const List<CryptoNetwork> payout = [payoutBsc, payoutSolana];
}
