import 'package:e_book_library/shared/domain/entities/entities.dart';

class ReviewResponse {
  final String id;
  final String bookId;
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final int rating;
  final String? content;
  final int helpfulCount;
  final String createdAt;
  final String updatedAt;

  const ReviewResponse({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    required this.rating,
    this.content,
    required this.helpfulCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReviewResponse.fromJson(Map<String, dynamic> json) {
    return ReviewResponse(
      id: json['id'] as String,
      bookId: json['book_id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      userAvatarUrl: json['user_avatar_url'] as String?,
      rating: json['rating'] as int,
      content: json['content'] as String?,
      helpfulCount: json['helpful_count'] as int? ?? 0,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Review toEntity() {
    return Review(
      id: id,
      userName: userName,
      userAvatar: userAvatarUrl,
      rating: rating.toDouble(),
      content: content ?? '',
      date: DateTime.parse(createdAt),
      helpfulCount: helpfulCount,
    );
  }
}

class CreateReviewRequest {
  final int rating;
  final String? content;

  const CreateReviewRequest({required this.rating, this.content});

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'rating': rating,
      if (content != null) 'content': content,
    };
  }
}
