import 'package:get/get.dart';
import 'package:zolan/core/data/config_repository.dart';
import 'package:zolan/model/common/zl_country.dart';

class ZlCountries extends GetxService {
  ZlCountries(this._repository);

  final ConfigRepository _repository;

  ZlCountryCatalog? _catalog;

  static ZlCountries get to => Get.find<ZlCountries>();

  List<ZlCountry> get all => _catalog?.countries ?? const [];

  ZlCountry get defaultCountry {
    final catalog = _catalog!;
    return catalog.countries.firstWhere((country) => country.code == catalog.defaultCountryCode);
  }

  Future<void> load() async {
    if (_catalog != null) return;
    _catalog = await _repository.getCountries();
  }

  ZlCountry byDial(String? dial) => (dial == null ? null : findByDial(dial)) ?? defaultCountry;

  ZlCountry? findByDial(String dial) {
    final normalized = dial.startsWith('+') ? dial : '+$dial';
    return all.where((country) => country.dial == normalized).firstOrNull;
  }

  ZlCountry? byCountry(String name) => all.where((country) => country.name == name).firstOrNull;

  String nameOfCode(String code) => all.where((country) => country.code == code).firstOrNull?.name ?? code;
}
