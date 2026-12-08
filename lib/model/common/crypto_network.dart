enum CryptoNetwork {
  solana('Solana', 'SPL'),
  polygon('Polygon', 'ERC20'),
  ethereum('Ethereum', 'ERC20'),
  base('Base', 'ERC20'),
  sui('Sui', 'SUI'),
  bsc('BNB Smart Chain', 'BEP20');

  const CryptoNetwork(this.name, this.standard);

  final String name;
  final String standard;

  String get label => '$name ($standard)';

  static CryptoNetwork? fromLabel(String? label) {
    for (final network in values) {
      if (network.label == label) return network;
    }
    return null;
  }
}
