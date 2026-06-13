class Borrow {
  const Borrow({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    this.coverUrl,
    this.copyId,
    required this.formatType,
    required this.status,
    required this.borrowedAt,
    required this.dueDate,
    this.returnedAt,
    this.renewalCount = 0,
    this.maxRenewals = 0,
    this.lateFeePerDay = 0.0,
    this.totalFee = 0.0,
  });

  final String id;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final String? coverUrl;
  final String? copyId;
  final String formatType;
  final String status;
  final String borrowedAt;
  final String dueDate;
  final String? returnedAt;
  final int renewalCount;
  final int maxRenewals;
  final double lateFeePerDay;
  final double totalFee;

  bool get isReturned => status == 'returned';
  bool get isActive => status == 'active';
  bool get canRenew => renewalCount < maxRenewals;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      'coverUrl': coverUrl,
      'copyId': copyId,
      'formatType': formatType,
      'status': status,
      'borrowedAt': borrowedAt,
      'dueDate': dueDate,
      'returnedAt': returnedAt,
      'renewalCount': renewalCount,
      'maxRenewals': maxRenewals,
      'lateFeePerDay': lateFeePerDay,
      'totalFee': totalFee,
    };
  }

  factory Borrow.fromJson(Map<String, dynamic> json) {
    return Borrow(
      id: (json['id'] as String?) ?? '',
      bookId: (json['bookId'] as String?) ?? '',
      bookTitle: (json['bookTitle'] as String?) ?? '',
      bookAuthor: (json['bookAuthor'] as String?) ?? '',
      coverUrl: json['coverUrl'] as String?,
      copyId: json['copyId'] as String?,
      formatType: (json['formatType'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      borrowedAt: (json['borrowedAt'] as String?) ?? '',
      dueDate: (json['dueDate'] as String?) ?? '',
      returnedAt: json['returnedAt'] as String?,
      renewalCount: (json['renewalCount'] as num?)?.toInt() ?? 0,
      maxRenewals: (json['maxRenewals'] as num?)?.toInt() ?? 0,
      lateFeePerDay: (json['lateFeePerDay'] as num?)?.toDouble() ?? 0.0,
      totalFee: (json['totalFee'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
