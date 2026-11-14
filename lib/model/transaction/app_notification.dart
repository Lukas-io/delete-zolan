enum NotificationKind {
  transaction('Transaction'),
  security('Security'),
  rate('Rates'),
  promotion('Offers'),
  system('Updates');

  const NotificationKind(this.label);

  final String label;

  static NotificationKind fromCode(String? code) {
    return NotificationKind.values.firstWhere(
      (kind) => kind.name == code,
      orElse: () => NotificationKind.system,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.kind,
    this.read = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      kind: NotificationKind.fromCode(json['kind'] as String?),
      read: json['read'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationKind kind;
  final bool read;

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? createdAt,
    NotificationKind? kind,
    bool? read,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      kind: kind ?? this.kind,
      read: read ?? this.read,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'kind': kind.name,
    'read': read,
  };
}
