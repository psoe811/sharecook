import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../models/auth_state.dart';

class AuthNotifier extends AsyncNotifier {
  @override
  Future<AuthState> build() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null && session.user != null) {
      return AuthState(isAuthenticated: true, userId: session.user!.id);
    } else {
      return AuthState(isAuthenticated: false);
    }
  }

  Future<void> signUp() async {
    state = const AsyncValue.loading();
    
  }
}