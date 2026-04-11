import 'package:dartz/dartz.dart';
import 'package:e_book_library/features/notifications/domain/repositories/notifications_repository.dart';

/// Marks every notification as read in a single operation
class MarkAllRead {
  final NotificationsRepository repository;

  const MarkAllRead(this.repository);

  Future<Either<String, void>> call() {
    return repository.markAllRead();
  }
}
