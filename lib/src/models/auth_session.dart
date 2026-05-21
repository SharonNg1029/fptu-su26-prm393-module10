class AuthSession {
  const AuthSession({
    required this.token,
    required this.displayName,
    required this.emailOrUsername,
    required this.loginMode,
    required this.expiresAt,
  });

  final String token;
  final String displayName;
  final String emailOrUsername;
  final String loginMode;
  final DateTime expiresAt;
}
