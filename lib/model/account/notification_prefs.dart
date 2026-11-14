class NotificationPrefs {
  const NotificationPrefs({
    this.transactionPush = true,
    this.securityAlerts = true,
    this.rateAlerts = false,
    this.promotions = false,
    this.emailReceipts = true,
    this.smsAlerts = false,
  });

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) {
    return NotificationPrefs(
      transactionPush: json['transactionPush'] as bool? ?? true,
      securityAlerts: json['securityAlerts'] as bool? ?? true,
      rateAlerts: json['rateAlerts'] as bool? ?? false,
      promotions: json['promotions'] as bool? ?? false,
      emailReceipts: json['emailReceipts'] as bool? ?? true,
      smsAlerts: json['smsAlerts'] as bool? ?? false,
    );
  }

  final bool transactionPush;
  final bool securityAlerts;
  final bool rateAlerts;
  final bool promotions;
  final bool emailReceipts;
  final bool smsAlerts;

  NotificationPrefs copyWith({
    bool? transactionPush,
    bool? securityAlerts,
    bool? rateAlerts,
    bool? promotions,
    bool? emailReceipts,
    bool? smsAlerts,
  }) {
    return NotificationPrefs(
      transactionPush: transactionPush ?? this.transactionPush,
      securityAlerts: securityAlerts ?? this.securityAlerts,
      rateAlerts: rateAlerts ?? this.rateAlerts,
      promotions: promotions ?? this.promotions,
      emailReceipts: emailReceipts ?? this.emailReceipts,
      smsAlerts: smsAlerts ?? this.smsAlerts,
    );
  }

  Map<String, dynamic> toJson() => {
    'transactionPush': transactionPush,
    'securityAlerts': securityAlerts,
    'rateAlerts': rateAlerts,
    'promotions': promotions,
    'emailReceipts': emailReceipts,
    'smsAlerts': smsAlerts,
  };
}
