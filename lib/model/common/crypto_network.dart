enum CryptoNetwork {
  solana('Solana', 'SPL', 'solana'),
  polygon('Polygon', 'ERC20', 'polygon'),
  ethereum('Ethereum', 'ERC20', 'ethereum'),
  base('Base', 'ERC20', 'base'),
  sui('Sui', 'SUI', 'sui'),
  bsc('BNB Smart Chain', 'BEP20', 'bsc');

  const CryptoNetwork(this.name, this.standard, this._icon);

  final String name;
  final String standard;
  final String _icon;

  String get iconAsset => 'assets/networks/$_icon.svg';

  String get label => '$name ($standard)';

  static CryptoNetwork? fromLabel(String? label) {
    for (final network in values) {
      if (network.label == label) return network;
    }
    return null;
  }
}
