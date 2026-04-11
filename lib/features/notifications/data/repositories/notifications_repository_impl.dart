import 'package:dartz/dartz.dart';
import 'package:e_book_library/features/notifications/data/models/notification_model.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification_entity.dart';
import 'package:e_book_library/features/notifications/domain/repositories/notifications_repository.dart';

/// Mock implementation — replace with API calls in production
class NotificationsRepositoryImpl implements NotificationsRepository {
  // In-memory store so mutations (mark-read, delete) survive the session
  final List<NotificationModel> _store = List.from(_seedNotifications());

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  @override
  Future<Either<String, List<AppNotification>>> getNotifications() async {
    await _simulateDelay();
    // Return newest first
    final sorted = [..._store]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Right(sorted);
  }

  @override
  Future<Either<String, AppNotification>> markAsRead({
    required String notificationId,
  }) async {
    await _simulateDelay(ms: 200);
    final index = _store.indexWhere((n) => n.id == notificationId);
    if (index == -1) return const Left('Notification not found');
    _store[index] = _store[index].copyWith(isRead: true);
    return Right(_store[index]);
  }

  @override
  Future<Either<String, void>> markAllRead() async {
    await _simulateDelay(ms: 300);
    for (var i = 0; i < _store.length; i++) {
      _store[i] = _store[i].copyWith(isRead: true);
    }
    return const Right(null);
  }

  @override
  Future<Either<String, void>> deleteNotification({
    required String notificationId,
  }) async {
    await _simulateDelay(ms: 200);
    _store.removeWhere((n) => n.id == notificationId);
    return const Right(null);
  }

  @override
  Future<Either<String, int>> getUnreadCount() async {
    await _simulateDelay(ms: 100);
    return Right(_store.where((n) => !n.isRead).length);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<void> _simulateDelay({int ms = 400}) async {
    await Future.delayed(Duration(milliseconds: ms));
  }

  // ---------------------------------------------------------------------------
  // Seed data — realistic mix of types, read states, and timestamps
  // ---------------------------------------------------------------------------

  static List<NotificationModel> _seedNotifications() {
    final now = DateTime.now();

    return [
      // ── TODAY ────────────────────────────────────────────────────────────
      NotificationModel(
        id: 'notif_1',
        type: NotificationType.bookAvailable,
        title: 'Your book is ready!',
        body:
            '"Atomic Habits" by James Clear is now available. You have 48 hours to pick it up before it is released to the next person on the waitlist.',
        createdAt: now.subtract(const Duration(hours: 1)),
        isRead: false,
        actionId: 'book_atomic_habits',
      ),
      NotificationModel(
        id: 'notif_2',
        type: NotificationType.dueSoon,
        title: 'Return reminder — 2 days left',
        body:
            '"The Psychology of Money" is due on ${_formatDate(now.add(const Duration(days: 2)))}. Renew online to avoid late fees.',
        createdAt: now.subtract(const Duration(hours: 3)),
        isRead: false,
        actionId: 'borrow_psych_money',
      ),
      NotificationModel(
        id: 'notif_3',
        type: NotificationType.newArrival,
        title: 'New arrivals in Fiction',
        body:
            '12 new titles have been added to your favourite genre this week, including works by Colson Whitehead and Zadie Smith.',
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: false,
        actionId: null,
      ),
      NotificationModel(
        id: 'notif_4',
        type: NotificationType.reservationConfirmed,
        title: 'Reservation confirmed',
        body:
            'Your reservation for "Dune: Messiah" (Physical copy) has been confirmed. It will be held at the front desk for 72 hours.',
        createdAt: now.subtract(const Duration(hours: 8)),
        isRead: true,
        actionId: 'book_dune_messiah',
      ),

      // ── YESTERDAY ────────────────────────────────────────────────────────
      NotificationModel(
        id: 'notif_5',
        type: NotificationType.overdue,
        title: 'Overdue — action required',
        body:
            '"Sapiens: A Brief History" was due yesterday. A late fee of \$0.25/day is now accruing. Please return or renew immediately.',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        isRead: false,
        actionId: 'borrow_sapiens',
      ),
      NotificationModel(
        id: 'notif_6',
        type: NotificationType.bookAvailable,
        title: 'Waitlist — your turn!',
        body:
            '"The Midnight Library" PDF edition is now available for download. Your 72-hour checkout window starts now.',
        createdAt: now.subtract(const Duration(days: 1, hours: 6)),
        isRead: true,
        actionId: 'book_midnight_library',
      ),
      NotificationModel(
        id: 'notif_7',
        type: NotificationType.systemAnnouncement,
        title: 'Library hours update',
        body:
            'The library will close early at 4 PM this Saturday for a staff development day. Digital borrowing remains available 24/7.',
        createdAt: now.subtract(const Duration(days: 1, hours: 10)),
        isRead: true,
        actionId: null,
      ),

      // ── EARLIER ──────────────────────────────────────────────────────────
      NotificationModel(
        id: 'notif_8',
        type: NotificationType.newArrival,
        title: 'Recommended for you',
        body:
            'Based on your reading history, you might enjoy "Think Again" by Adam Grant — rated 4.8 by 2,400 readers.',
        createdAt: now.subtract(const Duration(days: 3, hours: 4)),
        isRead: true,
        actionId: 'book_think_again',
      ),
      NotificationModel(
        id: 'notif_9',
        type: NotificationType.reservationConfirmed,
        title: 'Audiobook reservation confirmed',
        body:
            '"Project Hail Mary" audiobook narrated by Ray Porter is reserved for you. Download available from your Library tab.',
        createdAt: now.subtract(const Duration(days: 4)),
        isRead: true,
        actionId: 'book_project_hail_mary',
      ),
      NotificationModel(
        id: 'notif_10',
        type: NotificationType.systemAnnouncement,
        title: 'App updated — new reading features',
        body:
            'Version 2.1 brings dark mode for the PDF reader, per-chapter audiobook progress, and faster search. Enjoy!',
        createdAt: now.subtract(const Duration(days: 6)),
        isRead: true,
        actionId: null,
      ),
      NotificationModel(
        id: 'notif_11',
        type: NotificationType.dueSoon,
        title: 'Return reminder — 2 days left',
        body:
            '"Educated" by Tara Westover is due ${_formatDate(now.subtract(const Duration(days: 4)))}. It has now been returned. No action required.',
        createdAt: now.subtract(const Duration(days: 7)),
        isRead: true,
        actionId: 'borrow_educated',
      ),
    ];
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
