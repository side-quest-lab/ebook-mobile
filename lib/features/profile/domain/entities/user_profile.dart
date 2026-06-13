import 'package:equatable/equatable.dart';

import 'package:e_book_library/features/auth/domain/entities/membership_tier.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.avatarUrl,
    this.bio,
    this.phone,
    this.favoriteGenres = const <String>[],
    this.booksRead = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalReadingTimeMinutes = 0,
    this.joinDate,
    this.tier = 'FREE',
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? avatarUrl;
  final String? bio;
  final String? phone;
  final List<String> favoriteGenres;
  final int booksRead;
  final int currentStreak;
  final int longestStreak;
  final int totalReadingTimeMinutes;
  final String? joinDate;
  final String tier;

  MembershipTier get membershipTier => MembershipTierParser.fromString(tier);

  String get fullName {
    final String combined = '$firstName $lastName'.trim();
    return combined.isEmpty ? email : combined;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'avatar_url': avatarUrl,
      'bio': bio,
      'phone': phone,
      'favorite_genres': favoriteGenres.join(','),
      'books_read': booksRead,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'total_reading_time_minutes': totalReadingTimeMinutes,
      'join_date': joinDate,
      'tier': tier,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final dynamic rawGenres = json['favorite_genres'];
    final List<String> genres = rawGenres is List
        ? rawGenres.map((dynamic e) => e.toString()).toList()
        : rawGenres is String
            ? rawGenres
                .split(',')
                .map((String e) => e.trim())
                .where((String e) => e.isNotEmpty)
                .toList()
            : <String>[];

    return UserProfile(
      id: (json['id'] as String?) ?? '',
      firstName: (json['first_name'] as String?) ?? '',
      lastName: (json['last_name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      phone: json['phone'] as String?,
      favoriteGenres: genres,
      booksRead: (json['books_read'] as num?)?.toInt() ?? 0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
      totalReadingTimeMinutes:
          (json['total_reading_time_minutes'] as num?)?.toInt() ?? 0,
      joinDate: json['join_date'] as String?,
      tier: (json['tier'] as String?) ?? 'FREE',
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        firstName,
        lastName,
        email,
        avatarUrl,
        bio,
        phone,
        favoriteGenres,
        booksRead,
        currentStreak,
        longestStreak,
        totalReadingTimeMinutes,
        joinDate,
        tier,
      ];
}
