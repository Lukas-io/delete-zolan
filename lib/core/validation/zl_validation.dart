class ZlValidation {
  const ZlValidation.valid() : isValid = true, message = null;

  const ZlValidation.invalid(String this.message) : isValid = false;

  final bool isValid;
  final String? message;
}
