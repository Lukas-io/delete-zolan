enum KybStatus {
  notStarted('NOT_STARTED'),
  inProgress('IN_PROGRESS'),
  inReview('IN_REVIEW'),
  verified('VERIFIED');

  const KybStatus(this.wire);

  final String wire;

  bool get isOpenForEditing => this == notStarted || this == inProgress;
}

class KybStep {
  const KybStep({required this.id, required this.isDone});

  final String id;
  final bool isDone;
}

class KybState {
  const KybState({required this.status, required this.steps});

  final KybStatus status;
  final List<KybStep> steps;

  KybStep? get nextStep {
    for (final step in steps) {
      if (!step.isDone) return step;
    }
    return null;
  }

  bool get canSubmit => status.isOpenForEditing && nextStep == null;

  int get doneCount => steps.where((step) => step.isDone).length;

  double get progress => steps.isEmpty ? 0 : doneCount / steps.length;
}
