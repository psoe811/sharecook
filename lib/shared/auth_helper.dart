import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_palette.dart';

/// Default border radius for authentication dialogs.
///
/// Used consistently across all authentication-related UI components
/// to maintain visual harmony with the application's design system.
const _defaultRadius = BorderRadius.all(Radius.circular(16));

/// A helper class for managing authentication requirements in the application.
///
/// This class provides utility methods for checking authentication status
/// and prompting users to log in when required. It centralizes authentication
/// logic to ensure consistent behavior across different features that require
/// user authentication.
///
/// The primary method [ensureLoggedIn] checks if a user is authenticated
/// and shows an appropriate dialog if not, guiding the user to either
/// log in, create an account, or cancel the action.
///
/// This class is stateless and contains only static methods.
class AuthHelper {
  /// Checks if the user is logged in, showing an authentication prompt if not.
  ///
  /// This is the main authentication gatekeeper for the application.
  /// It performs the following actions:
  /// 1. Checks the current authentication state via Riverpod
  /// 2. If the user is authenticated, returns `true` immediately
  /// 3. If not authenticated, shows a dialog with three options:
  ///    - Cancel: Closes the dialog and returns `false`
  ///    - Create account: Navigates to registration page
  ///    - Log in: Navigates to login page
  /// 4. Returns `false` if the user cancels or navigates to auth pages
  ///
  /// Parameters:
  /// - [context]: The build context for showing dialogs and navigation
  /// - [ref]: The Riverpod WidgetRef for accessing authentication state
  ///
  /// Returns a [Future] that resolves to `true` if the user is authenticated,
  /// or `false` if not authenticated (after handling the auth flow).
  ///
  /// Example usage:
  /// ```dart
  /// final isAuthenticated = await AuthHelper.ensureLoggedIn(context, ref);
  /// if (isAuthenticated) {
  ///   // Perform authenticated action
  ///   addToFavorites(recipeId);
  /// }
  /// ```
  ///
  /// Important: Always check the mounted state after async operations
  /// when using this method, as it may trigger navigation that could
  /// dispose the current widget.
  static Future<bool> ensureLoggedIn(BuildContext context, WidgetRef ref) async {
    // Check current authentication state
    final authState = ref.read(authProvider).value;
    final userId = authState?.userId;

    // User is not authenticated
    if (userId == null || userId.isEmpty) {
      // Show authentication required dialog
      final String? action = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: _defaultRadius),
          title: const Text('Anmeldung erforderlich'),
          content: const Text(
            'Melden Sie sich an oder erstellen Sie ein Konto, um diese Funktion zu nutzen.',
          ),
          actions: [
            Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12, 
              runSpacing: 8,
              children: [
                // Cancel button
                SizedBox(
                  width: 140,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, 'cancel'),
                    child: const Text(
                      'Abbrechen',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                
                // Create account button
                SizedBox(
                  width: 150,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, 'register'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppPalette.primary),
                      foregroundColor: AppPalette.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: _defaultRadius,
                      ),
                    ),
                    child: const Text('Konto erstellen'),
                  ),
                ),

                // Login button
                SizedBox(
                  width: 140,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, 'login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppPalette.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: _defaultRadius,
                      ),
                    ),
                    child: const Text('Einloggen'),
                  ),
                ),
              ],
            ),
          ),
          ],
        ),
      );

      // Check if widget is still mounted after async operation
      if (!context.mounted) return false;

      // Handle user's choice
      if (action == 'login') {
        if (!context.mounted) return false;
        Navigator.pushNamed(context, '/login');
      } else if (action == 'register') {
        if (!context.mounted) return false;
        Navigator.pushNamed(context, '/register');
      }
      // User is not authenticated (either cancelled or navigated to auth pages)
      return false;
    }
    // User is authenticated
    return true;
  }
}