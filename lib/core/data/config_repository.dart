import 'package:zolan/model/common/app_config.dart';
import 'package:zolan/model/common/zl_country.dart';

abstract interface class ConfigRepository {
  Future<AppConfig> load();

  Future<ZlCountryCatalog> getCountries();
}
