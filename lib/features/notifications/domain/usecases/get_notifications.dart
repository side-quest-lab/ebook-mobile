import 'package:dartz/dartz.dart';
import '../entities/notification_entity.dart';
import '../repositories/notifications_repository.dart';

/// Returns the full list of notifications ordered by newest first
class GetNotifications {
  final NotificationsRepository repository;

  const GetNotifications(this.repository);

  Future<Either<String, List<AppNotification>>> call() {
    return repository.getNotifications();
  }
}
