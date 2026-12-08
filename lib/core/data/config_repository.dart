import 'package:zolan/core/data/mock_config.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/model/common/app_config.dart';
import 'package:zolan/model/common/zl_country.dart';

abstract interface class ConfigRepository {
  Future<AppConfig> load();

  Future<ZlCountryCatalog> getCountries();
}

class MockConfigRepository implements ConfigRepository {
  const MockConfigRepository();

  @override
  Future<AppConfig> load() async {
    await Future<void>.delayed(MockConfig.latency);
    return AppConfig(
      minSupportedVersion: MockSwitches.forceUpdate.value ? MockConfig.unsupportedVersion : MockConfig.supportedVersion,
      timings: MockConfig.timings,
      uploads: MockConfig.uploads,
      disabledChannels: MockSwitches.disabledChannels.value,
      isConvertDisabled: MockSwitches.convertDisabled.value,
      isMaintenance: MockSwitches.maintenance.value,
      notice: MockSwitches.configNotice.value ? MockConfig.notice : null,
    );
  }

  @override
  // TODO(api): GAPS S71 countries with dial code, flag, phone length and grouping are not served yet
  Future<ZlCountryCatalog> getCountries() async {
    await Future<void>.delayed(MockConfig.latency);
    return MockConfig.countries;
  }
}
