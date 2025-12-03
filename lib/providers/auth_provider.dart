import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../models/auth_state.dart';
import 'dart:async';

class AuthNotifier extends AsyncNotifier<AuthState> {
  Timer? _emailConfirmTimer;
  @override
  Future<AuthState> build() async {
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      return AuthState(
        isAuthenticated: true,
        userId: session.user.id,
      );
    }

    return AuthState(isAuthenticated: false);
  }

  Future<void> signUp(String email, String pwd) async {
    state = const AsyncValue.loading();

    try {
      final res = await Supabase.instance.client.auth.signUp(
        email: email,
        password: pwd,
        emailRedirectTo: 'myapp://auth-callback',
      );

      User? user = res.user;

      state = AsyncValue.data(
        AuthState(
          isAuthenticated: false,
          emailSent: true,
          userId: user?.id,
        ),
      );
      _pollEmailConfirmation(email, pwd);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void _pollEmailConfirmation(String email, String pwd) {
    _emailConfirmTimer?.cancel();
    _emailConfirmTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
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
              userId: user.id,
            ),
          );
          _emailConfirmTimer?.cancel();
        }
      } catch (_) {
      }
    });
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
