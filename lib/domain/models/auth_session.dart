class AuthSession {
  final String authKey;
  final String companyName;
  final bool profileCompleted;

  const AuthSession({
    required this.authKey,
    required this.companyName,
    required this.profileCompleted,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      authKey: (json['auth_key'] as String?) ?? '',
      companyName: (json['company_name'] as String?) ?? '',
      profileCompleted: (json['profile_completed'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'auth_key': authKey,
      'company_name': companyName,
      'profile_completed': profileCompleted,
    };
  }

  AuthSession copyWith({
    String? authKey,
    String? companyName,
    bool? profileCompleted,
  }) {
    return AuthSession(
      authKey: authKey ?? this.authKey,
      companyName: companyName ?? this.companyName,
      profileCompleted: profileCompleted ?? this.profileCompleted,
    );
  }
}
