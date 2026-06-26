import 'package:equatable/equatable.dart';

class NotificationPreferences extends Equatable {
  const NotificationPreferences({
    required this.preferences,
  });

  final Map<String, bool> preferences;

  bool isEnabled(String type) => preferences[type] ?? false;

  NotificationPreferences withPreference(String type, bool enabled) {
    final Map<String, bool> next = Map<String, bool>.from(preferences);
    next[type] = enabled;
    return NotificationPreferences(preferences: next);
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    final dynamic raw = json['preferences'];
    if (raw is Map) {
      return NotificationPreferences(
        preferences: raw.map(
          (dynamic key, dynamic value) => MapEntry<String, bool>(
            key.toString(),
            value == true,
          ),
        ),
      );
    }
    return const NotificationPreferences(preferences: <String, bool>{});
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'preferences': preferences};
  }

  @override
  List<Object?> get props => <Object?>[preferences];
}