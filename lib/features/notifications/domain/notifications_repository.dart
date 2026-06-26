import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification.dart';
import 'package:e_book_library/features/notifications/domain/entities/unread_count.dart';

abstract class NotificationsRepository {
  Future<Paged<Notification>> list({
    bool unread,
    int offset,
    int limit,
  });

  Future<UnreadCount> getUnreadCount();

  Future<Notification> markRead(String id);

  Future<void> markAllRead();

  Future<void> delete(String id);
}
