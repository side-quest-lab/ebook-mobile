import 'package:dartz/dartz.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification_entity.dart';
import 'package:e_book_library/features/notifications/domain/repositories/notifications_repository.dart';

/// Returns the full list of notifications ordered by newest first
class GetNotifications {
  final NotificationsRepository repository;

  const GetNotifications(this.repository);

  Future<Either<String, List<AppNotification>>> call() {
    return repository.getNotifications();
  }
}
