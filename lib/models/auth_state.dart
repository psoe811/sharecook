class AuthState {
  final bool isAuthenticated;
  final String? userId;
  final String? email;
  final bool? emailSent;
  final Object? error;
  final String? username;

  const AuthState({
    required this.isAuthenticated,
    this.userId,
    this.email,
    this.emailSent = false,
    this.error,
    this.username,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? userId,
    String? email,
    bool? emailSent,
    Object? error,
    String? username,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      emailSent: emailSent ?? this.emailSent,
      error: error,
      username: username,
    );
  }
}
