class ReadingStat {
  const ReadingStat({
    required this.id,
    required this.date,
    this.pagesRead = 0,
    this.readingTimeMinutes = 0,
    this.booksCompleted = 0,
  });

  factory ReadingStat.fromJson(Map<String, dynamic> json) {
    return ReadingStat(
      id: (json['id'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      pagesRead: (json['pagesRead'] as num?)?.toInt() ?? 0,
      readingTimeMinutes: (json['readingTimeMinutes'] as num?)?.toInt() ?? 0,
      booksCompleted: (json['booksCompleted'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String date;
  final int pagesRead;
  final int readingTimeMinutes;
  final int booksCompleted;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'date': date,
      'pagesRead': pagesRead,
      'readingTimeMinutes': readingTimeMinutes,
      'booksCompleted': booksCompleted,
    };
  }
}
