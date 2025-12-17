import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../models/auth_state.dart';
import 'dart:async';

/// Authentification Notifier. Houses various methods related to authentification such as signup and login.<br>
/// Stores authentification information in an AuthState.
class AuthNotifier extends AsyncNotifier<AuthState> {
  final supabase = Supabase.instance.client;
  Timer? _emailConfirmTimer;
  @override
  Future<AuthState> build() async {
    final session = supabase.auth.currentSession;

    if (session != null) {
      User user = session.user;
      String? url = user.userMetadata?['avatarURL'];
      return AuthState(
        isAuthenticated: true,
        userId: user.id,
        email: user.email,
        emailSent: true,
        username: user.userMetadata?['display_name'],
        profilePicture: url != null ? Image.network(url, fit: BoxFit.cover) : Icon(Icons.person),
        pictureURL: url,
        role: user.userMetadata?['role'] ?? 'user'
      );
    }

    return AuthState(
      isAuthenticated: false,
      profilePicture: Icon(
        Icons.person,
      ),
      role: 'guest'
    );
  }

  /// Signs up a new user.<br>
  /// Throws an exception if the provided email is already registered.<br>
  /// TODO: Apparently just logs you in if the e-mail/password combo already exists lol (shouldn't be like that).
  Future<void> signUp(String email, String pwd, String username) async {
    // Buffering the previous data for use in error handling
    final AuthState? previousData = state.asData?.value;
    // The state is being declared as loading.
    state = const AsyncValue.loading();

    try {
      // This is the actual call to Supabase for the signup.
      final res = await supabase.auth.signUp(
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
        previousData!.copyWith(
          userId: user?.id,
          emailSent: true,
          username: username
        ),
      );
      _pollEmailConfirmation(email, pwd, previousData);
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
  void _pollEmailConfirmation(String email, String pwd, AuthState previousData) {
    _emailConfirmTimer?.cancel();
    _emailConfirmTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      try {
        final res = await supabase.auth.signInWithPassword(
          email: email,
          password: pwd
        );
        User user = res.user!;
        if (user.emailConfirmedAt != null) {
          state = AsyncValue.data(
            previousData.copyWith(
              isAuthenticated: true,
              email: email,
              role: 'user',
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
      final res = await supabase.auth.signInWithPassword(
        email: email,
        password: pwd
      );

      User? user = res.user;

      if (user != null) {
        String? url = user.userMetadata?['avatarURL'];
        state = AsyncValue.data(
          previousData!.copyWith(
            isAuthenticated: true,
            emailSent: true,
            email: email,
            userId: user.id,
            username: user.userMetadata?['display_name'],
            profilePicture: url != null ? Image.network(url, fit: BoxFit.cover) : Icon(Icons.person),
            role: user.userMetadata?['role'] ?? 'user',
          ),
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
      await supabase.auth.signOut();

      User? user = supabase.auth.currentUser;

      if (user == null) {
        state = AsyncValue.data(
          AuthState(
            isAuthenticated: false,
            profilePicture: Icon(Icons.person),
            role: 'guest',
          ),
        );
      } else {
        if (previousData != null) {
          state = AsyncValue.data(previousData.copyWith(error: 'Failed to log out user'));
        }
      }
    } catch (e, st) {
      if (previousData != null) {
        state = AsyncValue.data(previousData.copyWith(error: e));
      } else {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> setProfilePicture(File newImage, String fileName) async {
    final AuthState? previousData = state.asData?.value;
    state = AsyncValue.loading();

    try {
      final imageBytes = await newImage.readAsBytes();
      final String supabaseName = '${DateTime.now().millisecondsSinceEpoch}_${fileName.replaceAll(" ", "_")}';
      await supabase.storage.from('avatars').uploadBinary(
        supabaseName,
        imageBytes
      );
      final String imageURL = supabase.storage.from('avatars').getPublicUrl(supabaseName);
      final res = await supabase.auth.updateUser(
        UserAttributes(
          data: {'avatarURL': imageURL}
        ),
      );
      final User? updatedUser = res.user;

      if (updatedUser != null && previousData != null) {
        state = AsyncValue.data(previousData.copyWith(
          pictureURL: imageURL,
          profilePicture: Image.network(imageURL, fit: BoxFit.cover),
        ));

        if (previousData.pictureURL != null ) {
          final segments = Uri.parse(previousData.pictureURL!).pathSegments;
          final index = segments.indexOf('avatars');
          if (index == -1 || index + 1 >= segments.length) {
            throw Exception('Ungültige Supabase Storage URL');
          }
            await supabase.storage.from('avatars')
                          .remove(segments.sublist(index + 1));
        }

        //TODO !!! THIS IS A REALLY BAD WAY OF DOING THIS, THE AVATAR SHOULD BE FETCHED AND NOT GLOBALLY UPDATED !!!
        await supabase.from('recipe_comments')
                .update({'author_avatar_url': imageURL})
                .eq('author_id', state.asData!.value.userId!);
      } else {
        state = AsyncValue.error('Oh Oh, Stinky', StackTrace.current);
      }
    } catch (e, st) {
      if (previousData != null) {
        state = AsyncValue.data(previousData.copyWith(error: e));
      } else {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> setUsername(String newUsername) async {
    final AuthState? previousData = state.asData?.value;
    state = AsyncValue.loading();

    try {
      final res = await supabase.auth.updateUser(
        UserAttributes(
          data: {'display_name': newUsername}
        ),
      );
      final User? updatedUser = res.user;
      if (updatedUser != null && previousData != null) {
        state = AsyncValue.data(previousData.copyWith(username: newUsername));

        //TODO !!! AGAIN, THIS IS A REALLY BAD WAY OF DOING THIS, THE NAME SHOULD BE FETCHED AND NOT GLOBALLY UPDATED !!!
        supabase.from('recipe_comments')
                .update({'author_name': newUsername})
                .eq('author_id', state.asData!.value.userId!);
      } else {
        state = AsyncValue.error('Oh Oh, Stinky', StackTrace.current);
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
