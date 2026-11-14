enum DevicePlatform { ios, android }

class TrustedDevice {
  const TrustedDevice({
    required this.id,
    required this.name,
    required this.platform,
    required this.lastSeen,
    this.isCurrent = false,
    this.notice,
  });

  final String id;
  final String name;
  final DevicePlatform platform;
  final DateTime lastSeen;
  final bool isCurrent;
  final String? notice;
}
