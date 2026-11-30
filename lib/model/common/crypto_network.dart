enum CryptoNetwork {
  tron('Tron', 'TRC20'),
  ethereum('Ethereum', 'ERC20'),
  bsc('BNB Smart Chain', 'BEP20'),
  solana('Solana', 'SPL'),
  polygon('Polygon', 'ERC20');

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
