import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/model/common/app_config.dart';

abstract interface class ConfigRepository {
  Future<AppConfig> load();
}

class MockConfigRepository implements ConfigRepository {
  const MockConfigRepository();

  static const Duration _latency = Duration(milliseconds: 250);
  static const String _unsupportedVersion = '999.0.0';
  static const String _supportedVersion = '0.0.0';
  static const String _notice = 'Some payment partners are slower than usual today.';

  @override
  Future<AppConfig> load() async {
    await Future<void>.delayed(_latency);
    return AppConfig(
      minSupportedVersion: MockSwitches.forceUpdate.value ? _unsupportedVersion : _supportedVersion,
      disabledChannels: MockSwitches.disabledChannels.value,
      isConvertDisabled: MockSwitches.convertDisabled.value,
      isMaintenance: MockSwitches.maintenance.value,
      notice: MockSwitches.configNotice.value ? _notice : null,
    );
  }
}
