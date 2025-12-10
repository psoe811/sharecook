import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../data/models/auth_state.dart';
import 'dart:async';

/// Authentification Notifier. Houses various methods related to authentification such as signup and login.<br>
/// Stores authentification information in an AuthState.
class AuthNotifier extends AsyncNotifier<AuthState> {
  Timer? _emailConfirmTimer;
  @override
  Future<AuthState> build() async {
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      User user = session.user;
      return AuthState(
        isAuthenticated: true,
        userId: user.id,
        email: user.email,
        emailSent: true,
        username: user.userMetadata?['display_name']
      );
    }

    return AuthState(isAuthenticated: false);
  }

  /// Signs up a new user.<br>
  /// Throws an exception if the provided email is already registered.
  Future<void> signUp(String email, String pwd, String username) async {
    // Buffering the previous data for use in error handling
    final AuthState? previousData = state.asData?.value;
    // The state is being declared as loading.
    state = const AsyncValue.loading();

    try {
      // This is the actual call to Supabase for the signup.
      final res = await Supabase.instance.client.auth.signUp(
        email: email,
        password: pwd,
        emailRedirectTo: 'myapp://auth-callback',
        data: {
          'display_name': username
        }
      );

      User? user = res.user;

      // Sets the state to the newly created user.
      // isAuthenticated is set to false because the user has not yet confirmed their mail.
      state = AsyncValue.data(
        AuthState(
          isAuthenticated: false,
          userId: user?.id,
          emailSent: true,
          username: user?.userMetadata?['display_name']
        ),
      );
      _pollEmailConfirmation(email, pwd);
    } catch (e, st) {
      if (previousData != null) {
        state = AsyncValue.data(previousData.copyWith(error: e));
      } else {
        state = AsyncValue.error(e, st);
      }
    }
  }

  /// Periodically tries to log in the user.<br>
  /// Sets isAuthenticated to true on success.
  void _pollEmailConfirmation(String email, String pwd) {
    _emailConfirmTimer?.cancel();
    _emailConfirmTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      try {
        final res = await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: pwd
        );
        User user = res.user!;
        if (user.emailConfirmedAt != null) {
          state = AsyncValue.data(
            AuthState(
              isAuthenticated: true,
              emailSent: true,
              email: email,
              userId: user.id,
              username: user.userMetadata?['display_name'],
            ),
          );
          _emailConfirmTimer?.cancel();
        }
      } catch (_) {
      }
    });
  }

  Future<void> login(String email, String pwd) async {
    final AuthState? previousData = state.asData?.value;
    state = const AsyncValue.loading();
    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: pwd
      );

      User? user = res.user;

      if (user != null) {
        state = AsyncValue.data(
          AuthState(
            isAuthenticated: true,
            emailSent: true,
            email: email,
            userId: user.id,
            username: user.userMetadata?['display_name']
          )
        );
      }
    } catch (e, st) {
      if (previousData != null) {
        state = AsyncValue.data(previousData.copyWith(error: e));
      } else {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> logout() async {
    final AuthState? previousData = state.asData?.value;
    state = AsyncValue.loading();

    try {
      final res = await Supabase.instance.client.auth.signOut();

      User? user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        state = AsyncValue.data(AuthState(isAuthenticated: false));
      }
    } catch (e, st) {
      if (previousData != null) {
        state = AsyncValue.data(previousData.copyWith(error: e));
      } else {
        state = AsyncValue.error(e, st);
      }
    }
  }

  void reset(AuthState user) {
    state = AsyncValue.data(user);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
