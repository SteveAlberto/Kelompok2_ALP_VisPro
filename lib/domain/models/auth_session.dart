class AuthSession {
  final String authKey;
  final String companyName;
  final bool profileCompleted;
  final bool rememberMe;
  final DateTime? expiresAt;

  const AuthSession({
    required this.authKey,
    required this.companyName,
    required this.profileCompleted,
    this.rememberMe = false,
    this.expiresAt,
  });

  bool get isExpired {
    final expiry = expiresAt;
    if (expiry == null) {
      return false;
    }
    return DateTime.now().isAfter(expiry);
  }

  factory AuthSession.fromJson(
    Map<String, dynamic> json, {
    bool rememberMe = false,
    DateTime? expiresAt,
  }) {
    final rawExpires = json['expires_at'] as String?;
    return AuthSession(
      authKey: (json['auth_key'] as String?) ?? '',
      companyName: (json['company_name'] as String?) ?? '',
      profileCompleted: (json['profile_completed'] as bool?) ?? false,
      rememberMe: (json['remember_me'] as bool?) ?? rememberMe,
      expiresAt: expiresAt ??
          (rawExpires != null ? DateTime.tryParse(rawExpires) : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'auth_key': authKey,
      'company_name': companyName,
      'profile_completed': profileCompleted,
      'remember_me': rememberMe,
      'expires_at': expiresAt?.toIso8601String(),
    };
  }

  AuthSession copyWith({
    String? authKey,
    String? companyName,
    bool? profileCompleted,
    bool? rememberMe,
    DateTime? expiresAt,
    bool clearExpiresAt = false,
  }) {
    return AuthSession(
      authKey: authKey ?? this.authKey,
      companyName: companyName ?? this.companyName,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      rememberMe: rememberMe ?? this.rememberMe,
      expiresAt: clearExpiresAt ? null : (expiresAt ?? this.expiresAt),
    );
  }
}
