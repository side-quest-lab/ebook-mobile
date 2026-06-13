import 'package:e_book_library/features/notifications/domain/entities/notification.dart';

abstract class NotificationsRepository {
  Future<List<Notification>> list({
    bool unread,
    int offset,
    int limit,
  });

  Future<Notification> markRead(String id);

  Future<void> markAllRead();

  Future<void> delete(String id);
}
