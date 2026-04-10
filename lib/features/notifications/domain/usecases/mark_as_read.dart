import 'package:dartz/dartz.dart';
import '../entities/notification_entity.dart';
import '../repositories/notifications_repository.dart';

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
