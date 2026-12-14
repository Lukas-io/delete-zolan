enum KybStatus {
  notStarted('NOT_STARTED'),
  inProgress('IN_PROGRESS'),
  inReview('IN_REVIEW'),
  verified('VERIFIED');

  const KybStatus(this.wire);

  final String wire;

  bool get isOpenForEditing => this == notStarted || this == inProgress;
}

abstract final class KybStepIds {
  static const String businessInfo = 'business_info';
  static const String address = 'address';
  static const String documents = 'documents';
  static const String owners = 'owners';

  static const Map<String, double> barFill = {businessInfo: 0.11, address: 0.28, documents: 0.41, owners: 0.68};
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
