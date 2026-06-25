import 'package:equatable/equatable.dart';

class UnreadCount extends Equatable {
  const UnreadCount({required this.count});

  final int count;

  factory UnreadCount.fromJson(Map<String, dynamic> json) {
    return UnreadCount(
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'count': count};
  }

  @override
  List<Object?> get props => <Object?>[count];
}