import 'package:flutter/material.dart';

/// Keeps track of user information during runtime.
class AuthState {
  final bool isAuthenticated;
  final String? userId;
  final String? email;
  final bool? emailSent;
  final Object? error;
  final String? username;
  final Widget profilePicture;
  final String? pictureURL;
  final String role;

  const AuthState({
    required this.isAuthenticated,
    this.userId,
    this.email,
    this.emailSent = false,
    this.error,
    this.username,
    required this.profilePicture,
    this.pictureURL,
    required this.role,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? userId,
    String? email,
    bool? emailSent,
    Object? error,
    String? username,
    Widget? profilePicture,
    String? pictureURL,
    String? role,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      emailSent: emailSent ?? this.emailSent,
      error: error ?? this.error,
      username: username ?? this.username,
      profilePicture: profilePicture ?? this.profilePicture,
      pictureURL: pictureURL ?? this.pictureURL,
      role: role ?? this.role,
    );
  }
}
