import 'package:equatable/equatable.dart';

/// Borrow status enum
enum BorrowStatus { active, returned, overdue, cancelled }

/// Borrow entity representing a borrowed book
class Borrow extends Equatable {
  final String id;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final String bookCoverUrl;
  final String formatType; // 'physical', 'pdf', 'audiobook'
  final BorrowStatus status;
  final DateTime borrowedDate;
  final DateTime dueDate;
  final DateTime? returnedDate;
  final int? copyId; // For physical books
  final String? qrCodeUrl; // QR code for physical checkout
  final double? fee;
  final bool isOverdue;
  final int? renewalCount;

  const Borrow({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    required this.bookCoverUrl,
    required this.formatType,
    required this.status,
    required this.borrowedDate,
    required this.dueDate,
    this.returnedDate,
    this.copyId,
    this.qrCodeUrl,
    this.fee,
    this.isOverdue = false,
    this.renewalCount,
  });

  /// Calculate days remaining until due date
  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(dueDate)) return 0;
    return dueDate.difference(now).inDays;
  }

  /// Calculate days overdue
  int get daysOverdue {
    if (!isOverdue) return 0;
    final now = DateTime.now();
    return now.difference(dueDate).inDays;
  }

  /// Check if renewable
  bool get isRenewable {
    return status == BorrowStatus.active &&
        !isOverdue &&
        (renewalCount == null || renewalCount! < 2);
  }

  @override
  List<Object?> get props => [id];
}

/// Borrow limits entity
class BorrowLimit extends Equatable {
  final int maxPhysicalBooks;
  final int currentPhysicalBooks;
  final int maxDigitalBooks;
  final int currentDigitalBooks;
  final int totalBorrowed;
  final int maxTotalBorrows;
  final MembershipTier tier;

  const BorrowLimit({
    required this.maxPhysicalBooks,
    required this.currentPhysicalBooks,
    required this.maxDigitalBooks,
    required this.currentDigitalBooks,
    required this.totalBorrowed,
    required this.maxTotalBorrows,
    required this.tier,
  });

  bool get canBorrowPhysical => currentPhysicalBooks < maxPhysicalBooks;
  bool get canBorrowDigital => currentDigitalBooks < maxDigitalBooks;
  bool get canBorrowAny => totalBorrowed < maxTotalBorrows;

  int get remainingPhysicalBorrows => maxPhysicalBooks - currentPhysicalBooks;
  int get remainingDigitalBorrows => maxDigitalBooks - currentDigitalBooks;

  @override
  List<Object?> get props => [tier];
}

/// Membership tier enum
enum MembershipTier {
  free,
  premium,
  vip,
}

/// Borrow fee structure
class BorrowFee extends Equatable {
  final double dailyLateFee;
  final double maxFeePerBook;
  final double? replacementFee;
  final bool isPremium;

  const BorrowFee({
    required this.dailyLateFee,
    required this.maxFeePerBook,
    this.replacementFee,
    this.isPremium = false,
  });

  /// Calculate late fee based on days overdue
  double calculateLateFee(int daysOverdue) {
    final fee = daysOverdue * dailyLateFee;
    return fee > maxFeePerBook ? maxFeePerBook : fee;
  }

  @override
  List<Object?> get props => [dailyLateFee, maxFeePerBook];
}
