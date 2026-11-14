import 'package:zolan/model/common/device_signals.dart';

enum IntegrityResponse { reportOnly, warn, blockMoneyActions, signOut }

abstract interface class ZlIntegrityEffects {
  Future<void> report(IntegrityLevel level);

  void showBanner(IntegrityLevel level);

  void blockMoneyActions(IntegrityLevel level);

  Future<void> signOut(IntegrityLevel level);

  void clear();
}

abstract final class ZlIntegrityPolicy {
  static const IntegrityResponse selected = IntegrityResponse.reportOnly;

  static Future<void> respond(IntegrityLevel level, ZlIntegrityEffects effects) async {
    effects.clear();
    if (level == IntegrityLevel.clean) return;
    switch (selected) {
      case IntegrityResponse.reportOnly:
        await effects.report(level);
      case IntegrityResponse.warn:
        await effects.report(level);
        effects.showBanner(level);
      case IntegrityResponse.blockMoneyActions:
        await effects.report(level);
        effects.blockMoneyActions(level);
      case IntegrityResponse.signOut:
        await effects.report(level);
        await effects.signOut(level);
    }
  }
}
