class BusinessOption {
  const BusinessOption({required this.id, required this.label});

  final String id;
  final String label;
}

class BusinessDocumentSlot {
  const BusinessDocumentSlot({required this.id, required this.label, required this.isRequired});

  final String id;
  final String label;
  final bool isRequired;
}

class OwnerRules {
  const OwnerRules({
    required this.minAgeYears,
    required this.maxAgeYears,
    required this.minOwnershipPercent,
    required this.maxOwnershipPercent,
  });

  final int minAgeYears;
  final int maxAgeYears;
  final double minOwnershipPercent;
  final double maxOwnershipPercent;
}

class BusinessOptions {
  const BusinessOptions({
    required this.companyTypes,
    required this.industries,
    required this.annualTurnovers,
    required this.incomeSources,
    required this.monthlyVolumes,
    required this.payoutCounts,
    required this.states,
    required this.proofOfAddressTypes,
    required this.idDocumentTypes,
    required this.genders,
    required this.documentSlots,
    required this.ownerRules,
  });

  final List<BusinessOption> companyTypes;
  final List<BusinessOption> industries;
  final List<BusinessOption> annualTurnovers;
  final List<BusinessOption> incomeSources;
  final List<BusinessOption> monthlyVolumes;
  final List<BusinessOption> payoutCounts;
  final List<BusinessOption> states;
  final List<BusinessOption> proofOfAddressTypes;
  final List<BusinessOption> idDocumentTypes;
  final List<BusinessOption> genders;
  final List<BusinessDocumentSlot> documentSlots;
  final OwnerRules ownerRules;

  static String labelOf(List<BusinessOption> options, String? id) {
    for (final option in options) {
      if (option.id == id) return option.label;
    }
    return '';
  }
}
