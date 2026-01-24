import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages the application's theme mode (light/dark/system).
///
/// This notifier provides centralized control over the theme mode
/// and allows theme changes to be propagated throughout the app
/// using Riverpod state management.
class ThemeNotifier extends Notifier<ThemeMode> {
  /// Initializes the notifier with the system theme mode.
  ///
  /// The initial theme follows the device's system preference.
  @override
  ThemeMode build() {
    return ThemeMode.system; 
  }

  /// Changes the current theme mode.
  ///
  /// Updates the theme state, which automatically triggers UI updates
  /// in all widgets watching [themeModeProvider].
  ///
  /// Example:
  /// ```dart
  /// ref.read(themeModeProvider.notifier).setTheme(ThemeMode.dark);
  /// ```
  void setTheme(ThemeMode mode) {
    state = mode;
  }
}

/// Provider for theme mode state management.
///
/// Watch for theme changes or use `.notifier` to update.
final themeModeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() {
  return ThemeNotifier();
});