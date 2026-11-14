class ZlApiException implements Exception {
  const ZlApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
