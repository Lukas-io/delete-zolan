import 'package:zolan/core/validation/zl_input_rule.dart';

class CryptoNetwork {
  const CryptoNetwork({
    required this.id,
    required this.name,
    required this.label,
    required this.addressRule,
    required this.icon,
  });

  factory CryptoNetwork.fromJson(Map<String, dynamic> json) {
    return CryptoNetwork(
      id: json['id'] as String,
      name: json['name'] as String,
      label: json['label'] as String,
      icon: json['icon'] as String,
      addressRule: ZlInputRule(pattern: json['addressPattern'] as String, message: json['addressMessage'] as String),
    );
  }

  final String id;
  final String name;
  final String label;
  final String icon;
  final ZlInputRule addressRule;

  String get iconAsset => 'assets/networks/$icon.svg';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'label': label,
    'icon': icon,
    'addressPattern': addressRule.pattern,
    'addressMessage': addressRule.message,
  };

  @override
  bool operator ==(Object other) => other is CryptoNetwork && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
