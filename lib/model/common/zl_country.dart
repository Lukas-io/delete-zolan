import 'package:flutter/foundation.dart';

@immutable
class ZlCountry {
  const ZlCountry({
    required this.code,
    required this.name,
    required this.dial,
    required this.flagAsset,
    required this.phoneLength,
    required this.phoneGroups,
  });

  final String code;
  final String name;
  final String dial;
  final String flagAsset;
  final int phoneLength;
  final List<int> phoneGroups;

  @override
  bool operator ==(Object other) => other is ZlCountry && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

class ZlCountryCatalog {
  const ZlCountryCatalog({required this.countries, required this.defaultCountryCode});

  final List<ZlCountry> countries;
  final String defaultCountryCode;
}
