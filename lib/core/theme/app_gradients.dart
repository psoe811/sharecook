import 'package:flutter/material.dart';
import 'app_palette.dart';

/// Collection of gradient definitions used throughout the application.
///
/// Provides consistent gradient styles for cards and UI elements,
/// with automatic theme-aware variants (light/dark).
abstract class AppGradients {
  /// Light theme gradient for recipe cards in shared components.
  ///
  /// Creates a subtle grey-to-white gradient effect.
  /// Used for recipe cards that appear in multiple pages (homepage,
  /// favorites, my-recipes, etc.) and are located in shared components.
  static LinearGradient get cardSharedLight => LinearGradient(
    begin: Alignment.topLeft,    
    end: Alignment.bottomRight, 
    colors: [
      AppPalette.greyWithAlpha(100, 0.5),
      AppPalette.whiteOpacity90,
    ],
  );

  /// Dark theme gradient for recipe cards in shared components.
  ///
  /// Dark variant using grey tones for recipe cards in shared components.
  static LinearGradient get cardSharedDark => LinearGradient(
    begin: Alignment.topLeft,    
    end: Alignment.bottomRight, 
    colors: [
      AppPalette.grey870,
      AppPalette.grey800,
    ],
  );

   /// Returns the appropriate recipe card gradient for the current theme.
  ///
  /// Automatically selects between light and dark variants based on
  /// the current theme brightness. Used for recipe cards that are
  /// shared across multiple pages.
  ///
  /// Example:
  /// ```dart
  /// Container(
  ///   decoration: BoxDecoration(
  ///     gradient: AppGradients.cardShared(context),
  ///   ),
  /// )
  /// ```
  static LinearGradient cardShared(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? cardSharedDark : cardSharedLight;
  }

  /// Light theme gradient for planner/calendar cards.
  ///
  /// Uses warm yellow tones with transparency for planner elements.
  /// Specifically for weekly meal planner or calendar components.
  static LinearGradient get cardPlanerLight => LinearGradient(
    begin: Alignment.topLeft,    
    end: Alignment.bottomRight, 
    colors: [
      AppPalette.lightYellowAlpha02,
      AppPalette.whiteOpacity90,
    ],
  );

  /// Dark theme gradient for planner/calendar cards.
  ///
  /// Dark variant using sand and gold tones for planner elements.
  static LinearGradient get cardSPlanerDark => LinearGradient(
    begin: Alignment.topLeft,    
    end: Alignment.bottomRight, 
    colors: [
      AppPalette.goldSand,
      AppPalette.neutralSand,
    ],
  );

  /// Returns the appropriate planner card gradient for the current theme.
  ///
  /// Automatically selects between light and dark variants.
  static LinearGradient cardPlaner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? cardSPlanerDark : cardPlanerLight;
  }
}
