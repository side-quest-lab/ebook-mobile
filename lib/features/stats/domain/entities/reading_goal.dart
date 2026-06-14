class ReadingGoal {
  const ReadingGoal({
    required this.id,
    required this.type,
    required this.targetValue,
    required this.periodStart,
    required this.periodEnd,
    this.currentValue = 0,
    this.isActive = true,
  });

  factory ReadingGoal.fromJson(Map<String, dynamic> json) {
    return ReadingGoal(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      targetValue: (json['targetValue'] as num?)?.toInt() ?? 0,
      currentValue: (json['currentValue'] as num?)?.toInt() ?? 0,
      periodStart: (json['periodStart'] ?? '').toString(),
      periodEnd: (json['periodEnd'] ?? '').toString(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  final String id;
  final String type;
  final int targetValue;
  final int currentValue;
  final String periodStart;
  final String periodEnd;
  final bool isActive;

  double get progress {
    if (targetValue <= 0) return 0;
    final double raw = currentValue / targetValue;
    if (raw < 0) return 0;
    if (raw > 1) return 1;
    return raw;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'periodStart': periodStart,
      'periodEnd': periodEnd,
      'isActive': isActive,
    };
  }
}
