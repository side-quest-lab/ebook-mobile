import 'package:dartz/dartz.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification_entity.dart';

/// Contract for the notifications data source
abstract class NotificationsRepository {
  /// Fetch all notifications for the current user, newest first
  Future<Either<String, List<AppNotification>>> getNotifications();

  /// Mark a single notification as read
  Future<Either<String, AppNotification>> markAsRead({
    required String notificationId,
  });

  /// Mark every notification as read
  Future<Either<String, void>> markAllRead();

  /// Permanently delete a notification
  Future<Either<String, void>> deleteNotification({
    required String notificationId,
  });

  /// Return the number of unread notifications
  Future<Either<String, int>> getUnreadCount();
}
