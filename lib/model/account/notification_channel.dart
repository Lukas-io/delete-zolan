class NotificationChannel {
  const NotificationChannel({required this.id, required this.title, required this.detail, required this.isOn});

  final String id;
  final String title;
  final String detail;
  final bool isOn;

  NotificationChannel copyWith({bool? isOn}) {
    return NotificationChannel(id: id, title: title, detail: detail, isOn: isOn ?? this.isOn);
  }
}
