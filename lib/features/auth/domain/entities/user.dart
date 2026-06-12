import 'package:equatable/equatable.dart';

import 'membership_tier.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.avatarUrl,
    this.tier = MembershipTier.unknown,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? avatarUrl;
  final MembershipTier tier;

  String get fullName {
    final String combined = '$firstName $lastName'.trim();
    return combined.isEmpty ? email : combined;
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['id'] as String?) ?? '',
      firstName: (json['first_name'] as String?) ?? '',
      lastName: (json['last_name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      tier: MembershipTierParser.fromString(json['tier'] as String?),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    firstName,
    lastName,
    email,
    avatarUrl,
    tier,
  ];
}
