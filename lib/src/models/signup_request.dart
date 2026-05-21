class SignupRequest {
  const SignupRequest({
    required this.name,
    required this.emailOrUsername,
    required this.password,
  });

  final String name;
  final String emailOrUsername;
  final String password;
}
