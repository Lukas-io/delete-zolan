class BusinessDocument {
  const BusinessDocument({required this.slotId, required this.fileName, required this.sizeBytes, required this.path});

  final String slotId;
  final String fileName;
  final int sizeBytes;
  final String path;

  String get extension {
    final dot = fileName.lastIndexOf('.');
    return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  }

  String get sizeLabel => sizeBytes >= 1048576
      ? '${(sizeBytes / 1048576).toStringAsFixed(1)}MB'
      : '${(sizeBytes / 1024).ceil()}KB';
}
