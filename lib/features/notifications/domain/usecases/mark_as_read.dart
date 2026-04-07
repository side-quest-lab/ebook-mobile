import 'package:dartz/dartz.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification_entity.dart';
import 'package:e_book_library/features/notifications/domain/repositories/notifications_repository.dart';

/// Marks a single notification as read and returns the updated entity
class MarkAsRead {
  final NotificationsRepository repository;

  const MarkAsRead(this.repository);

  Future<Either<String, AppNotification>> call({
    required String notificationId,
  }) {
    return repository.markAsRead(notificationId: notificationId);
  }
}
