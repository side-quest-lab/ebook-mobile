import 'package:equatable/equatable.dart';

class Review extends Equatable {
  const Review({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    required this.rating,
    this.content,
    this.helpfulCount = 0,
    required this.createdAt,
  });

  final String id;
  final String bookId;
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final int rating;
  final String? content;
  final int helpfulCount;
  final String createdAt;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: (json['id'] as String?) ?? '',
      bookId: (json['bookId'] as String?) ?? '',
      userId: (json['userId'] as String?) ?? '',
      userName: (json['userName'] as String?) ?? '',
      userAvatarUrl: json['userAvatarUrl'] as String?,
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      content: json['content'] as String?,
      helpfulCount: (json['helpfulCount'] as num?)?.toInt() ?? 0,
      createdAt: (json['createdAt'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'bookId': bookId,
      'userId': userId,
      'userName': userName,
      'userAvatarUrl': userAvatarUrl,
      'rating': rating,
      'content': content,
      'helpfulCount': helpfulCount,
      'createdAt': createdAt,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        bookId,
        userId,
        userName,
        userAvatarUrl,
        rating,
        content,
        helpfulCount,
        createdAt,
      ];
}
