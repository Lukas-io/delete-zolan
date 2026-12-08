class KycFlags {
  const KycFlags({required this.canMoveMoney, required this.isComplete, required this.showsVerifyCard});

  const KycFlags.none() : canMoveMoney = false, isComplete = false, showsVerifyCard = false;

  factory KycFlags.fromJson(Map<String, dynamic> json) {
    return KycFlags(
      canMoveMoney: json['canMoveMoney'] as bool? ?? false,
      isComplete: json['isComplete'] as bool? ?? false,
      showsVerifyCard: json['showsVerifyCard'] as bool? ?? false,
    );
  }

  final bool canMoveMoney;
  final bool isComplete;
  final bool showsVerifyCard;

  Map<String, dynamic> toJson() => {
    'canMoveMoney': canMoveMoney,
    'isComplete': isComplete,
    'showsVerifyCard': showsVerifyCard,
  };
}
