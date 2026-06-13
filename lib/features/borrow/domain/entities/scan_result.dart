class ScanResult {
  const ScanResult({
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    this.coverUrl,
    required this.copyId,
    required this.copyCode,
    required this.format,
    required this.status,
    this.location,
  });

  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final String? coverUrl;
  final String copyId;
  final String copyCode;
  final String format;
  final String status;
  final String? location;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      'coverUrl': coverUrl,
      'copyId': copyId,
      'copyCode': copyCode,
      'format': format,
      'status': status,
      'location': location,
    };
  }

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      bookId: (json['bookId'] as String?) ?? '',
      bookTitle: (json['bookTitle'] as String?) ?? '',
      bookAuthor: (json['bookAuthor'] as String?) ?? '',
      coverUrl: json['coverUrl'] as String?,
      copyId: (json['copyId'] as String?) ?? '',
      copyCode: (json['copyCode'] as String?) ?? '',
      format: (json['format'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      location: json['location'] as String?,
    );
  }
}
