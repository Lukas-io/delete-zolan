enum IntegrityLevel { clean, suspicious, compromised, tampered }

class ZlSignalReport {
  const ZlSignalReport({
    required this.deviceId,
    required this.platform,
    required this.appVersion,
    required this.integrity,
  });

  final String deviceId;
  final String platform;
  final String appVersion;
  final IntegrityLevel integrity;

  Map<String, Object?> toJson() => {
    'deviceId': deviceId,
    'platform': platform,
    'appVersion': appVersion,
    'integrity': integrity.name,
  };
}
