import 'package:dartz/dartz.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_entity.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart' show BookFormat;

/// Borrow repository interface
abstract class BorrowRepository {
  /// Get user's borrow limits
  Future<Either<String, BorrowLimit>> getBorrowLimits();

  /// Borrow a book
  /// Returns [Borrow] if successful, error message otherwise
  Future<Either<String, Borrow>> borrowBook({
    required String bookId,
    required BookFormat format,
    int? copyId,
  });

  /// Get active borrows for user
  Future<Either<String, List<Borrow>>> getActiveBorrows();

  /// Get borrow history
  Future<Either<String, List<Borrow>>> getBorrowHistory({
    int page = 1,
    int limit = 20,
  });

  /// Return a book
  Future<Either<String, void>> returnBook({
    required String borrowId,
    String? qrCodeData,
  });

  /// Renew a borrow
  Future<Either<String, Borrow>> renewBorrow({
    required String borrowId,
  });

  /// Get borrow details by ID
  Future<Either<String, Borrow>> getBorrowDetails({
    required String borrowId,
  });

  /// Cancel a reservation/borrow
  Future<Either<String, void>> cancelBorrow({
    required String borrowId,
  });

  /// Check if user can borrow a specific format
  Future<Either<String, bool>> canBorrowFormat({
    required BookFormat format,
  });

  /// Get QR code for physical book checkout
  Future<Either<String, String>> generateBorrowQRCode({
    required String borrowId,
  });
}
