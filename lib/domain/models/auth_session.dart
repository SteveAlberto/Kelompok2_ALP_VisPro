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
    final rawCompleted = json['profile_completed'];
    final completed = rawCompleted is bool
        ? rawCompleted
        : rawCompleted is num
            ? rawCompleted != 0
            : false;

    return AuthSession(
      authKey: (json['auth_key'] ?? '').toString(),
      companyName: (json['company_name'] ?? '').toString(),
      profileCompleted: completed,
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
