import 'package:equatable/equatable.dart';

class Notification extends Equatable {
  const Notification({
    required this.id,
    required this.type,
    required this.title,
    required this.createdAt,
    this.body,
    this.isRead = false,
    this.actionId,
    this.actionType,
  });

  final String id;
  final String type;
  final String title;
  final String? body;
  final bool isRead;
  final String? actionId;
  final String? actionType;
  final String createdAt;

  bool get isUnread => !isRead;

  bool get hasAction => actionId != null && actionId!.isNotEmpty;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type,
      'title': title,
      'body': body,
      'isRead': isRead,
      'actionId': actionId,
      'actionType': actionType,
      'createdAt': createdAt,
    };
  }

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: (json['id'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      body: json['body'] as String?,
      isRead: (json['isRead'] as bool?) ?? false,
      actionId: json['actionId'] as String?,
      actionType: json['actionType'] as String?,
      createdAt: (json['createdAt'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        type,
        title,
        body,
        isRead,
        actionId,
        actionType,
        createdAt,
      ];
}
