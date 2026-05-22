import 'package:dartz/dartz.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_entity.dart';
import 'package:e_book_library/features/borrow/domain/repositories/borrow_repository.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart'
    show BookFormat;

/// Mock implementation of BorrowRepository
/// Replace with actual API implementation in production
class BorrowRepositoryImpl implements BorrowRepository {
  // Mock data
  static const BorrowLimit _defaultLimit = BorrowLimit(
    maxPhysicalBooks: 5,
    currentPhysicalBooks: 2,
    maxDigitalBooks: 10,
    currentDigitalBooks: 4,
    totalBorrowed: 6,
    maxTotalBorrows: 15,
    tier: MembershipTier.free,
  );

  static final List<Borrow> _mockBorrows = [
    Borrow(
      id: 'borrow_1',
      bookId: 'book_1',
      bookTitle: 'The Great Gatsby',
      bookAuthor: 'F. Scott Fitzgerald',
      bookCoverUrl: 'https://example.com/covers/gatsby.jpg',
      formatType: 'physical',
      status: BorrowStatus.active,
      borrowedDate: DateTime.now().subtract(const Duration(days: 7)),
      dueDate: DateTime.now().add(const Duration(days: 7)),
      copyId: 12345,
      qrCodeUrl: 'https://api.elibrary.com/qr/borrow_1',
      fee: null,
      isOverdue: false,
      renewalCount: 0,
    ),
  ];

  @override
  Future<Either<String, BorrowLimit>> getBorrowLimits() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return const Right(_defaultLimit);
  }

  @override
  Future<Either<String, Borrow>> borrowBook({
    required String bookId,
    required BookFormat format,
    int? copyId,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    // Simulate random errors (10% chance)
    if (DateTime.now().millisecondsSinceEpoch % 10 == 0) {
      return const Left('Network error. Please try again.');
    }

    // Create mock borrow
    final now = DateTime.now();
    final borrow = Borrow(
      id: 'borrow_${now.millisecondsSinceEpoch}',
      bookId: bookId,
      bookTitle: 'Book Title', // Would come from API
      bookAuthor: 'Book Author',
      bookCoverUrl: 'https://example.com/cover.jpg',
      formatType: format.name,
      status: BorrowStatus.active,
      borrowedDate: now,
      dueDate: now.add(const Duration(days: 14)),
      copyId: copyId,
      qrCodeUrl: format == BookFormat.physical
          ? 'https://api.elibrary.com/qr/borrow_${now.millisecondsSinceEpoch}'
          : null,
      fee: null,
      isOverdue: false,
      renewalCount: 0,
    );

    return Right(borrow);
  }

  @override
  Future<Either<String, List<Borrow>>> getActiveBorrows() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_mockBorrows);
  }

  @override
  Future<Either<String, List<Borrow>>> getBorrowHistory({
    int page = 1,
    int limit = 20,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_mockBorrows);
  }

  @override
  Future<Either<String, void>> returnBook({
    required String borrowId,
    String? qrCodeData,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return const Right(null);
  }

  @override
  Future<Either<String, Borrow>> renewBorrow({required String borrowId}) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final borrow = _mockBorrows.firstWhere(
      (b) => b.id == borrowId,
      orElse: () => throw Exception('Borrow not found'),
    );

    // Renew for 7 more days
    final renewed = Borrow(
      id: borrow.id,
      bookId: borrow.bookId,
      bookTitle: borrow.bookTitle,
      bookAuthor: borrow.bookAuthor,
      bookCoverUrl: borrow.bookCoverUrl,
      formatType: borrow.formatType,
      status: borrow.status,
      borrowedDate: borrow.borrowedDate,
      dueDate: borrow.dueDate.add(const Duration(days: 7)),
      returnedDate: borrow.returnedDate,
      copyId: borrow.copyId,
      qrCodeUrl: borrow.qrCodeUrl,
      fee: borrow.fee,
      isOverdue: borrow.isOverdue,
      renewalCount: (borrow.renewalCount ?? 0) + 1,
    );

    return Right(renewed);
  }

  @override
  Future<Either<String, Borrow>> getBorrowDetails({
    required String borrowId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final borrow = _mockBorrows.firstWhere(
      (b) => b.id == borrowId,
      orElse: () => throw Exception('Borrow not found'),
    );

    return Right(borrow);
  }

  @override
  Future<Either<String, void>> cancelBorrow({required String borrowId}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return const Right(null);
  }

  @override
  Future<Either<String, bool>> canBorrowFormat({
    required BookFormat format,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    const limits = _defaultLimit;
    if (format == BookFormat.physical) {
      return Right(limits.canBorrowPhysical);
    }
    return Right(limits.canBorrowDigital);
  }

  @override
  Future<Either<String, String>> generateBorrowQRCode({
    required String borrowId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right('https://api.elibrary.com/qr/$borrowId');
  }
}
