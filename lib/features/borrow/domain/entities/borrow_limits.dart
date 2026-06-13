class BorrowLimits {
  const BorrowLimits({
    required this.tier,
    required this.maxPhysicalBooks,
    required this.maxDigitalBooks,
    required this.maxTotalBorrows,
    required this.maxRenewals,
    required this.borrowDurationDays,
    required this.dailyLateFee,
    required this.maxFeePerBook,
    required this.replacementFee,
    this.currentPhysicalBorrows = 0,
    this.currentDigitalBorrows = 0,
    this.currentTotalBorrows = 0,
  });

  final String tier;
  final int maxPhysicalBooks;
  final int maxDigitalBooks;
  final int maxTotalBorrows;
  final int maxRenewals;
  final int borrowDurationDays;
  final double dailyLateFee;
  final double maxFeePerBook;
  final double replacementFee;
  final int currentPhysicalBorrows;
  final int currentDigitalBorrows;
  final int currentTotalBorrows;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'tier': tier,
      'maxPhysicalBooks': maxPhysicalBooks,
      'maxDigitalBooks': maxDigitalBooks,
      'maxTotalBorrows': maxTotalBorrows,
      'maxRenewals': maxRenewals,
      'borrowDurationDays': borrowDurationDays,
      'dailyLateFee': dailyLateFee,
      'maxFeePerBook': maxFeePerBook,
      'replacementFee': replacementFee,
      'currentPhysicalBorrows': currentPhysicalBorrows,
      'currentDigitalBorrows': currentDigitalBorrows,
      'currentTotalBorrows': currentTotalBorrows,
    };
  }

  factory BorrowLimits.fromJson(Map<String, dynamic> json) {
    return BorrowLimits(
      tier: (json['tier'] as String?) ?? '',
      maxPhysicalBooks: (json['maxPhysicalBooks'] as num?)?.toInt() ?? 0,
      maxDigitalBooks: (json['maxDigitalBooks'] as num?)?.toInt() ?? 0,
      maxTotalBorrows: (json['maxTotalBorrows'] as num?)?.toInt() ?? 0,
      maxRenewals: (json['maxRenewals'] as num?)?.toInt() ?? 0,
      borrowDurationDays: (json['borrowDurationDays'] as num?)?.toInt() ?? 0,
      dailyLateFee: (json['dailyLateFee'] as num?)?.toDouble() ?? 0.0,
      maxFeePerBook: (json['maxFeePerBook'] as num?)?.toDouble() ?? 0.0,
      replacementFee: (json['replacementFee'] as num?)?.toDouble() ?? 0.0,
      currentPhysicalBorrows:
          (json['currentPhysicalBorrows'] as num?)?.toInt() ?? 0,
      currentDigitalBorrows:
          (json['currentDigitalBorrows'] as num?)?.toInt() ?? 0,
      currentTotalBorrows: (json['currentTotalBorrows'] as num?)?.toInt() ?? 0,
    );
  }
}
