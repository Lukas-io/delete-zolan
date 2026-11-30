enum ZlFieldIssue {
  emailInvalid,
  emailTaken,
  phoneInvalid,
  passwordMismatch,
  passwordTooShort,
  otpInvalid,
  otpIncorrect,
  pinIncorrect,
  pinMismatch,
  somethingWentWrong,
  server,
}

class ZlFieldFailure {
  const ZlFieldFailure(this.issue, {this.detail});

  const ZlFieldFailure.server(String message) : this(ZlFieldIssue.server, detail: message);

  final ZlFieldIssue issue;
  final String? detail;
}
