class UserResponse {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? avatarUrl;
  final String tier;

  const UserResponse({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.avatarUrl,
    required this.tier,
  });

  factory UserResponse.fromJson(dynamic json) {
    final map = json as Map<String, dynamic>;
    return UserResponse(
      id: map['id'] as String,
      firstName: map['first_name'] as String,
      lastName: map['last_name'] as String,
      email: map['email'] as String,
      avatarUrl: map['avatar_url'] as String?,
      tier: map['tier'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'tier': tier,
    };
  }
}
