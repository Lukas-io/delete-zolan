class DeleteReason {
  const DeleteReason({required this.id, required this.label, this.isOthers = false});

  final String id;
  final String label;
  final bool isOthers;
}
