class Chapter {
  const Chapter({
    required this.id,
    required this.title,
    this.durationSeconds = 0,
    this.audioKey = '',
  });

  final String id;
  final String title;
  final int durationSeconds;
  final String audioKey;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'durationSeconds': durationSeconds,
      'audioKey': audioKey,
    };
  }

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      audioKey: (json['audioKey'] as String?) ?? '',
    );
  }
}
