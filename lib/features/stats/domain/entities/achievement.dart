class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    this.description,
    this.iconUrl,
    this.category,
    this.threshold = 0,
    this.unlocked = false,
    this.unlockedAt,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: json['description'] as String?,
      iconUrl: json['iconUrl'] as String?,
      category: json['category'] as String?,
      threshold: (json['threshold'] as num?)?.toInt() ?? 0,
      unlocked: json['unlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] as String?,
    );
  }

  final String id;
  final String name;
  final String? description;
  final String? iconUrl;
  final String? category;
  final int threshold;
  final bool unlocked;
  final String? unlockedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'iconUrl': iconUrl,
      'category': category,
      'threshold': threshold,
      'unlocked': unlocked,
      'unlockedAt': unlockedAt,
    };
  }
}
