import 'package:dartz/dartz.dart';
import 'package:e_book_library/features/notifications/domain/repositories/notifications_repository.dart';

/// Permanently removes a single notification
class DeleteNotification {
  final NotificationsRepository repository;

  const DeleteNotification(this.repository);

  Future<Either<String, void>> call({required String notificationId}) {
    return repository.deleteNotification(notificationId: notificationId);
  }
}
