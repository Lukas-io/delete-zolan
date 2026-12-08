enum MoneyFlowOutcome {
  done,
  processing,
  wrongPin,
  needsStepUp,
  failed;

  bool get isFinished => this == done || this == processing;
}
