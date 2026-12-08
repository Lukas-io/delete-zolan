abstract interface class KybSection {
  bool get canContinue;

  Future<void> save();
}
