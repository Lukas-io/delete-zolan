class KycUpload {
  const KycUpload({required this.name, required this.sizeBytes, required this.path});

  final String name;
  final int sizeBytes;
  final String path;

  String get sizeLabel => sizeBytes < 1024 * 1024
      ? '${(sizeBytes / 1024).ceil()}KB'
      : '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
}
