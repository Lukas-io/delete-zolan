import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/model/account/notification_prefs.dart';

enum NotificationToggle {
  transactions(AccountCopy.transactionNotifications),
  promotional(AccountCopy.promotionalNotifications),
  accountUpdates(AccountCopy.accountPaymentUpdates),
  security(AccountCopy.securityNotifications);

  const NotificationToggle(this.label);

  final String label;

  bool isOn(NotificationPrefs prefs) => switch (this) {
    NotificationToggle.transactions => prefs.transactionPush,
    NotificationToggle.promotional => prefs.promotions,
    NotificationToggle.accountUpdates => prefs.emailReceipts,
    NotificationToggle.security => prefs.securityAlerts,
  };

  NotificationPrefs apply(NotificationPrefs prefs, bool value) => switch (this) {
    NotificationToggle.transactions => prefs.copyWith(transactionPush: value),
    NotificationToggle.promotional => prefs.copyWith(promotions: value),
    NotificationToggle.accountUpdates => prefs.copyWith(emailReceipts: value),
    NotificationToggle.security => prefs.copyWith(securityAlerts: value),
  };
}
