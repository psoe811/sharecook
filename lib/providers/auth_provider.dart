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
    late Session? session;
    try {
      AuthResponse res = await supabase.auth.refreshSession();
      session = res.session;
    } catch (e) {
      await supabase.auth.signOut();
      session = null;
    }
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
  /// Known issue: if the e-mail/password combination already exists, the user is logged in instead of getting an error.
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
      // isAuthenticated is not set to true yet because the user has not yet confirmed their mail.
      state = AsyncValue.data(
        previousData!.copyWith(
          userId: user?.id,
          emailSent: true,
          username: username,
          profilePicture: Icon(Icons.person),
        ),
      );
      await supabase.from('profiles')
        .insert({
          'id': user?.id,
          'username': username,
        });
      _pollEmailConfirmation(email, pwd, state.asData!.value);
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

  /// Logs in the User with the provided credentials.<br>
  Future<void> login(String email, String pwd) async {
    final AuthState? previousData = state.asData?.value;
    state = const AsyncValue.loading();
    try {
      final res = await supabase.auth.signInWithPassword(
        email: email,
        password: pwd
      );

      User? user = res.user;

      // Sets the correct information when the user is correctly returned by supabase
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
      // Doesn't immediately set AsyncValue.error to prevent infinite loading screens
      if (previousData != null) {
        state = AsyncValue.data(previousData.copyWith(error: e));
      } else {
        state = AsyncValue.error(e, st);
      }
    }
  }

  /// Logs out the currently logged in user.<br>
  /// Gets the user from the supabase session.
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

  /// Sets the provided image as the users new avatar.<br>
  /// Uploads the Image to supabase, so only the URL gets saved.
  Future<void> setProfilePicture(File newImage, String fileName) async {
    final AuthState? previousData = state.asData?.value;
    state = AsyncValue.loading();

    try {
      // Reading and uploading the image to supabase
      final imageBytes = await newImage.readAsBytes();
      final String supabaseName = '${DateTime.now().millisecondsSinceEpoch}_${fileName.replaceAll(" ", "_")}';
      await supabase.storage.from('avatars').uploadBinary(
        supabaseName,
        imageBytes
      );
      // Getting the URL from supabase and updating the supabase auth.users table
      final String imageURL = supabase.storage.from('avatars').getPublicUrl(supabaseName);
      final res = await supabase.auth.updateUser(
        UserAttributes(
          data: {'avatarURL': imageURL}
        ),
      );
      // Updating our own profiles table with the new URL
      await supabase.from('profiles')
        .update({'avatar_url': imageURL})
        .eq('id', supabase.auth.currentUser!.id);

      final User? updatedUser = res.user;

      if (updatedUser != null && previousData != null) {
        // If everything went smoothly, update local data to reflect supabase
        state = AsyncValue.data(previousData.copyWith(
          pictureURL: imageURL,
          profilePicture: Image.network(imageURL, fit: BoxFit.cover),
        ));

        // Deleting the previous user avatar from supabase storage
        if (previousData.pictureURL != null ) {
          final segments = Uri.parse(previousData.pictureURL!).pathSegments;
          final index = segments.indexOf('avatars');
          if (index == -1 || index + 1 >= segments.length) {
            throw Exception('Invalid Supabase avatar URL');
          }
            await supabase.storage.from('avatars')
                          .remove(segments.sublist(index + 1));
        }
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

  /// Sets the provided name as the users new username and syncs with supabase.
  Future<void> setUsername(String newUsername) async {
    final AuthState? previousData = state.asData?.value;
    state = AsyncValue.loading();

    try {
      // Updating supabases auth.users with the new username
      final res = await supabase.auth.updateUser(
        UserAttributes(
          data: {'display_name': newUsername}
        ),
      );
      // Updating our own profiles table with the new username
      await supabase.from('profiles')
        .update({'username': newUsername})
        .eq('id', supabase.auth.currentUser!.id);

      final User? updatedUser = res.user;
      if (updatedUser != null && previousData != null) {
        // Update local data to reflect supabase
        state = AsyncValue.data(previousData.copyWith(username: newUsername));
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

  /// Sets user data to the provided state
  void reset(AuthState user) {
    state = AsyncValue.data(user);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
