import 'package:equatable/equatable.dart';

/// Notification type enum — covers all in-app notification categories
enum NotificationType {
  /// A reserved/waitlisted book is now available for pickup or download
  bookAvailable,

  /// A borrowed book is due in 2 days
  dueSoon,

  /// A borrowed book is past its due date
  overdue,

  /// A reservation has been confirmed by the library
  reservationConfirmed,

  /// New arrivals or personalised recommendations
  newArrival,

  /// Library-wide system announcements (maintenance, policy, events)
  systemAnnouncement,
}

/// Immutable notification entity
class AppNotification extends Equatable {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  /// Optional deep-link data used to navigate on tap
  /// e.g. bookId, borrowId
  final String? actionId;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.actionId,
  });

  /// Return a copy of this notification with [isRead] set to true
  AppNotification markRead() => copyWith(isRead: true);

  AppNotification copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? body,
    DateTime? createdAt,
    bool? isRead,
    String? actionId,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      actionId: actionId ?? this.actionId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    createdAt,
    isRead,
    actionId,
  ];
}
