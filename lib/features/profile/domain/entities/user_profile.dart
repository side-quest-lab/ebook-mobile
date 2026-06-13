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
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'phone': phone,
      'favoriteGenres': favoriteGenres.join(','),
      'booksRead': booksRead,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'totalReadingTimeMinutes': totalReadingTimeMinutes,
      'joinDate': joinDate,
      'tier': tier,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final dynamic rawGenres = json['favoriteGenres'];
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
      firstName: (json['firstName'] as String?) ?? '',
      lastName: (json['lastName'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      bio: json['bio'] as String?,
      phone: json['phone'] as String?,
      favoriteGenres: genres,
      booksRead: (json['booksRead'] as num?)?.toInt() ?? 0,
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
      totalReadingTimeMinutes:
          (json['totalReadingTimeMinutes'] as num?)?.toInt() ?? 0,
      joinDate: json['joinDate'] as String?,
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
