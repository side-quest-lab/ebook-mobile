import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification_entity.dart';
import 'package:e_book_library/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:e_book_library/features/notifications/data/repositories/notifications_repository_impl.dart';

part 'notifications_provider.g.dart';

// ─────────────────────────────────────────────────────────────────────────────
// REPOSITORY
// ─────────────────────────────────────────────────────────────────────────────

@riverpod
NotificationsRepository notificationsRepository(Ref ref) {
  return NotificationsRepositoryImpl();
}

// ─────────────────────────────────────────────────────────────────────────────
// FILTER ENUM — drives the All / Unread chip tabs
// ─────────────────────────────────────────────────────────────────────────────

enum NotificationsFilter { all, unread }

// ─────────────────────────────────────────────────────────────────────────────
// ACTIVE FILTER STATE
// ─────────────────────────────────────────────────────────────────────────────

@riverpod
class NotificationsFilterNotifier extends _$NotificationsFilterNotifier {
  @override
  NotificationsFilter build() => NotificationsFilter.all;

  void setFilter(NotificationsFilter filter) {
    state = filter;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTIFICATIONS LIST STATE
// ─────────────────────────────────────────────────────────────────────────────

@riverpod
class NotificationsList extends _$NotificationsList {
  @override
  Future<List<AppNotification>> build() async {
    final repo = ref.read(notificationsRepositoryProvider);
    final result = await repo.getNotifications();
    return result.fold(
      (error) => throw Exception(error),
      (notifications) => notifications,
    );
  }

  /// Refresh from the data source
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(notificationsRepositoryProvider);
      final result = await repo.getNotifications();
      return result.fold(
        (error) => throw Exception(error),
        (notifications) => notifications,
      );
    });
  }

  /// Mark a single notification as read, updating state optimistically
  Future<void> markAsRead(String notificationId) async {
    // Optimistic local update first
    state.whenData((notifications) {
      state = AsyncValue.data(
        notifications
            .map((n) => n.id == notificationId ? n.markRead() : n)
            .toList(),
      );
    });

    // Persist to repository (fire-and-forget; refresh on failure)
    final repo = ref.read(notificationsRepositoryProvider);
    final result = await repo.markAsRead(notificationId: notificationId);
    result.fold(
      (_) => refresh(), // roll back on error
      (_) {},           // already updated optimistically
    );
  }

  /// Mark all notifications as read
  Future<void> markAllRead() async {
    // Optimistic local update
    state.whenData((notifications) {
      state = AsyncValue.data(
        notifications.map((n) => n.markRead()).toList(),
      );
    });

    final repo = ref.read(notificationsRepositoryProvider);
    final result = await repo.markAllRead();
    result.fold(
      (_) => refresh(),
      (_) {},
    );
  }

  /// Dismiss (delete) a notification, updating state optimistically
  Future<void> deleteNotification(String notificationId) async {
    // Capture current list in case we need to rollback
    final previous = state.value ?? [];

    // Optimistic remove
    state.whenData((notifications) {
      state = AsyncValue.data(
        notifications.where((n) => n.id != notificationId).toList(),
      );
    });

    final repo = ref.read(notificationsRepositoryProvider);
    final result = await repo.deleteNotification(
      notificationId: notificationId,
    );
    result.fold(
      (_) {
        // Rollback on error
        state = AsyncValue.data(previous);
      },
      (_) {},
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DERIVED PROVIDERS
// ─────────────────────────────────────────────────────────────────────────────

/// Filtered list based on the active chip tab
@riverpod
List<AppNotification> filteredNotifications(Ref ref) {
  final filter = ref.watch(notificationsFilterProvider);
  final notificationsAsync = ref.watch(notificationsListProvider);

  return notificationsAsync.when(
    data: (List<AppNotification> notifications) => switch (filter) {
      NotificationsFilter.all => notifications,
      NotificationsFilter.unread =>
        notifications.where((n) => !n.isRead).toList(),
    },
    loading: () => [],
    error: (_, __) => [],
  );
}

/// Count of unread notifications — used by the bell badge in the app bar
@riverpod
int unreadNotificationsCount(Ref ref) {
  final notificationsAsync = ref.watch(notificationsListProvider);
  return notificationsAsync.when(
    data: (List<AppNotification> notifications) =>
        notifications.where((n) => !n.isRead).length,
    loading: () => 0,
    error: (_, __) => 0,
  );
}

/// Groups the filtered list into date buckets: Today / Yesterday / Earlier
@riverpod
Map<String, List<AppNotification>> groupedNotifications(Ref ref) {
  final notifications = ref.watch(filteredNotificationsProvider);

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  final groups = <String, List<AppNotification>>{};

  for (final notif in notifications) {
    final date = DateTime(
      notif.createdAt.year,
      notif.createdAt.month,
      notif.createdAt.day,
    );

    final String key;
    if (date == today) {
      key = 'Today';
    } else if (date == yesterday) {
      key = 'Yesterday';
    } else {
      key = 'Earlier';
    }

    groups.putIfAbsent(key, () => []).add(notif);
  }

  // Preserve insertion order: Today → Yesterday → Earlier
  final ordered = <String, List<AppNotification>>{};
  for (final label in ['Today', 'Yesterday', 'Earlier']) {
    if (groups.containsKey(label)) {
      ordered[label] = groups[label]!;
    }
  }
  return ordered;
}
