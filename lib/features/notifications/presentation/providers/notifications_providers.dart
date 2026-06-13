import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/features/notifications/data/notifications_repository_impl.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification.dart';
import 'package:e_book_library/features/notifications/domain/notifications_repository.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

final Provider<NotificationsRepository> notificationsRepositoryProvider =
    Provider<NotificationsRepository>((Ref ref) {
  return NotificationsRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    cache: const CacheService(),
  );
});

final notificationsProvider =
    FutureProvider.family<List<Notification>, bool>(
  (Ref ref, bool unread) {
    return ref
        .watch(notificationsRepositoryProvider)
        .list(unread: unread, offset: 0, limit: 50);
  },
);

final Provider<Future<Notification> Function(String)> markReadProvider =
    Provider<Future<Notification> Function(String)>((Ref ref) {
  return (String id) async {
    final NotificationsRepository repo =
        ref.read(notificationsRepositoryProvider);
    final Notification updated = await repo.markRead(id);
    ref.invalidate(notificationsProvider);
    return updated;
  };
});

final Provider<Future<void> Function()> markAllReadProvider =
    Provider<Future<void> Function()>((Ref ref) {
  return () async {
    final NotificationsRepository repo =
        ref.read(notificationsRepositoryProvider);
    await repo.markAllRead();
    ref.invalidate(notificationsProvider);
  };
});

final Provider<Future<void> Function(String)> deleteNotificationProvider =
    Provider<Future<void> Function(String)>((Ref ref) {
  return (String id) async {
    final NotificationsRepository repo =
        ref.read(notificationsRepositoryProvider);
    await repo.delete(id);
    ref.invalidate(notificationsProvider);
  };
});

final FutureProvider<int> unreadCountProvider =
    FutureProvider<int>((Ref ref) {
  final AsyncValue<List<Notification>> unread =
      ref.watch(notificationsProvider(true));
  return unread.maybeWhen(
    data: (List<Notification> items) => items.length,
    orElse: () => 0,
  );
});
