import 'dart:async';

import 'package:zolan/model/common/device_signals.dart';
import 'package:zolan/model/common/money_permissions.dart';

abstract interface class PermissionsRepository {
  Stream<void> get invalidations;

  Future<MoneyPermissions> load();

  Future<void> reportSignals(ZlSignalReport report);
}
