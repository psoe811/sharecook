import 'package:flutter/material.dart';
import '../enums/challenge_level.dart';

/// A widget that displays a visual representation of recipe challenge levels.
///
/// This widget shows difficulty level icons for recipes with three levels:
/// - Easy (green/level 1)
/// - Medium (orange/level 2)
/// - Hard (red/level 3)
///
/// The widget loads icons from remote URLs and provides a fallback text
/// display if the image fails to load. This ensures users always see
/// a visual indicator of recipe difficulty, even with network issues.
///
/// The widget is customizable in size and provides appropriate aspect ratios
/// for the challenge level icons.
///
/// Example usage:
/// ```dart
/// ChallengeLevelIcon(
///   level: ChallengeLevel.medium,
///   width: 40,
///   height: 20,
/// )
/// ```
class ChallengeLevelIcon extends StatelessWidget {
  /// Determines which icon to show and what fallback text to display.
  final ChallengeLevel level;

  /// The width of the icon.
  ///
  /// Defaults to 30 logical pixels.
  /// The icon maintains its aspect ratio within this width.
  final double width;

  /// The height of the icon.
  ///
  /// Defaults to 15 logical pixels.
  /// The icon maintains its aspect ratio within this height.
  final double height;

  /// The font size for the fallback text display.
  ///
  /// Used when the icon image fails to load.
  /// Defaults to 10 logical pixels.
  final double fallbackFontSize;

   /// Creates a [ChallengeLevelIcon] widget.
  ///
  /// - [level]: Required, specifies which challenge level to display
  /// - [width]: Optional, icon width (defaults to 30)
  /// - [height]: Optional, icon height (defaults to 15)
  /// - [fallbackFontSize]: Optional, font size for error fallback (defaults to 10)
  /// - [key]: Widget key, forwarded to superclass constructor
  const ChallengeLevelIcon({
    super.key,
    required this.level,
    this.width = 30,
    this.height = 15,
    this.fallbackFontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      _iconUrl(level),
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          challengeLevelLabel(level),
          style: TextStyle(fontSize: fallbackFontSize),
        ),
      ),
    );
  }

  /// Returns the URL for the challenge level icon image.
  ///
  /// Maps each [ChallengeLevel] enum value to its corresponding
  /// icon URL stored in Supabase storage.
  ///
  /// - [difficulty]: The challenge level to get the icon URL for
  ///
  /// Returns a [String] URL pointing to the appropriate icon image.
  String _iconUrl(ChallengeLevel difficulty) {
    switch (difficulty) {
      case ChallengeLevel.easy:
        return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_1.png';
      case ChallengeLevel.medium:
        return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_2.png';
      case ChallengeLevel.hard:
        return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_3.png';
    }
  }

  /// Returns the human-readable label for a challenge level.
  ///
  /// Used as fallback text when the icon image fails to load.
  /// Provides a text-based alternative for accessibility and
  /// error recovery.
  ///
  /// - [level]: The challenge level to get the label for
  ///
  /// Returns a [String] containing the German display name for the level.
  String challengeLevelLabel(ChallengeLevel level) {
    switch (level) {
      case ChallengeLevel.easy:
        return 'Einfach';
      case ChallengeLevel.medium:
        return 'Mittel';
      case ChallengeLevel.hard:
        return 'Schwer';
    }
  }
}
