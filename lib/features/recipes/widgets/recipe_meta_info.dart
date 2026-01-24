import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/recipe.dart';
import '../../../shared/enums/challenge_level.dart';
import '../../../shared/widgets/time_formatter.dart';

/// A widget that displays key metadata information about a recipe.
///
/// This widget presents essential recipe information in a horizontal layout:
/// - Cooking time (with a clock icon)
/// - Difficulty level (with appropriate icon for easy/medium/hard)
/// - Number of servings (without icon, labeled as "Portionen")
///
/// Each metadata item is displayed in a consistent format with
/// proper error handling for missing images.
///
/// Example usage:
/// ```dart
/// RecipeMetaInfo(recipe: recipe)
/// ```
class RecipeMetaInfo extends StatelessWidget {
  /// The recipe object containing metadata to display.
  ///
  /// Must not be null. Provides cooking time, difficulty level,
  /// and serving information.
  final Recipe recipe;

  /// Creates a [RecipeMetaInfo] widget.
  ///
  /// The [recipe] parameter is required.
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeMetaInfo({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    // URL for the cooking time icon
    const timeIconUrl =
        "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Union.png"; 

    // Get appropriate difficulty icon URL based on challenge level
    final difficultyIconUrl = _difficultyIconFor(recipe.challenge);
    
    // Format servings text
    final servingsText = "${recipe.serves} Personen";
    
    // Format cooking time using the TimeFormatter utility
    final timeText = TimeFormatter.formatCookingTime(recipe.cookHours, recipe.cookMinutes);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Cooking time metadata item
          _MetaItem(
            iconUrl: timeIconUrl,
            label: timeText,
          ),
          const SizedBox(width: 20),

          // Difficulty level metadata item
          _MetaItem(
            iconUrl: difficultyIconUrl,
            label: recipe.challenge.displayName,
          ),
          const SizedBox(width: 35),

          // Servings metadata item (without icon)
          _MetaItemNoIcon(
            title: "Portionen",
            value: servingsText,
          ),
        ],
      ),
    );
  }

  /// Returns the appropriate icon URL for a given challenge level.
  ///
  /// Maps [ChallengeLevel] enum values to corresponding icon URLs
  /// stored in Supabase storage.
  ///
  /// - [level]: The challenge level (easy, medium, or hard)
  ///
  /// Returns a [String] URL pointing to the difficulty icon.
  static String _difficultyIconFor(ChallengeLevel level) {
    switch (level) {
      case ChallengeLevel.easy:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_1.png";
      case ChallengeLevel.medium:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_2.png";
      case ChallengeLevel.hard:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_3.png";
    }
  }
}

/// A private widget for displaying metadata items with an icon.
///
/// Used for cooking time and difficulty level items.
/// Displays an icon above a label in a centered column layout.
/// Includes error handling for failed image loading.
class _MetaItem extends StatelessWidget {
  /// The URL of the icon to display.
  ///
  /// Should point to a valid image resource. If loading fails,
  /// a placeholder broken image icon is displayed.
  final String iconUrl;

  /// The text label to display below the icon.
  final String label;

  /// Creates a [_MetaItem] widget.
  ///
  /// Both [iconUrl] and [label] are required.
  const _MetaItem({
    required this.iconUrl,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Fixed width for consistent spacing
      width: 100, 
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon container with fixed dimensions
          Container(
            width: 40,  
            height: 24, 
            alignment: Alignment.center,
            child: Image.network(
              iconUrl,
              width: 40,  
              height: 20,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Container(
                width: 20,
                height: 15,
                decoration: BoxDecoration(
                  color: AppPalette.grey200,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.broken_image, size: 18),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Label text
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// A private widget for displaying metadata items without an icon.
///
/// Used for servings information.
/// Displays a title (e.g., "Portionen") above a value (e.g., "4 Personen")
/// in a centered column layout.
class _MetaItemNoIcon extends StatelessWidget {
  /// The title/label to display at the top (e.g., "Portionen").
  ///
  /// Displayed in a bold, grey color to distinguish it from the value.
  final String title;

  /// The value to display below the title (e.g., "4 Personen").
  ///
  /// Displayed in normal weight, representing the actual data.
  final String value;

  /// Creates a [_MetaItemNoIcon] widget.
  ///
  /// Both [title] and [value] are required.
  const _MetaItemNoIcon({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Fixed width for consistent spacing
      width: 90, 
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Title container with fixed dimensions
          Container(
            width: 90,
            height: 24,
            alignment: Alignment.center,
            child: Text(
              title, 
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppPalette.grey400,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Value text
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
