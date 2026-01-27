import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// A reusable star rating widget for displaying and collecting ratings.
///
/// This widget provides a consistent star rating interface throughout the
/// application with customizable appearance and behavior. It can be used in
/// both display mode (read-only) and interactive mode (for user ratings).
///
/// Features:
/// - Configurable star size
/// - Support for half-star ratings
/// - Read-only display mode
/// - Interactive rating mode with callbacks
/// - Customizable star color
/// - Consistent spacing between stars
///
/// The widget is built on top of the `flutter_rating_bar` package and
/// provides a simplified, opinionated API for common rating use cases.
///
/// Example usage:
/// ```dart
/// // Display-only rating
/// AppRating(rating: 4.5, size: 20)
///
/// // Interactive rating
/// AppRating(
///   rating: currentRating,
///   readOnly: false,
///   onChanged: (newRating) => updateRating(newRating),
/// )
/// ```
class AppRating extends StatelessWidget {
  // The current rating value to display.
  ///
  /// Typically ranges from 0.0 to 5.0, where 0.0 shows empty stars.
  /// The widget displays this value visually with filled/empty stars.
  final double rating;

  /// The size of each star in logical pixels.
  ///
  /// Controls both width and height of the star icons.
  /// Defaults to 20 pixels.
  final double size;

   /// Whether the rating is read-only (non-interactive).
  ///
  /// When `true` (default), the stars are display-only and ignore user taps.
  /// When `false`, users can tap stars to set a new rating.
  final bool readOnly;

  /// Whether to allow half-star ratings.
  ///
  /// When `true` (default), users can select half-star increments (0.5, 1.5, etc.).
  /// When `false`, only whole-star ratings are allowed.
  /// This also affects display of existing ratings.
  final bool allowHalf;

  /// Callback triggered when the user selects a new rating.
  ///
  /// Only used when [readOnly] is `false`.
  /// Provides the new rating value (0.0 to 5.0) based on user selection.
  final ValueChanged<double>? onChanged;

  /// The color of filled stars.
  ///
  /// Empty stars use the default icon color (typically grey).
  /// Defaults to [AppPalette.primary] (the app's primary orange color).
  final Color color;

  /// Creates an [AppRating] widget.
  ///
  /// - [rating]: Required, the current rating value to display
  /// - [size]: Optional, star size in pixels (defaults to 20)
  /// - [readOnly]: Optional, whether stars are interactive (defaults to true)
  /// - [allowHalf]: Optional, whether to allow half-star ratings (defaults to true)
  /// - [onChanged]: Optional, callback for interactive ratings
  /// - [color]: Optional, color for filled stars (defaults to AppPalette.primary)
  /// - [key]: Widget key, forwarded to superclass constructor
  const AppRating({
    super.key,
    required this.rating,
    this.size = 20,
    this.readOnly = true,
    this.allowHalf = true,
    this.onChanged,
    this.color = AppPalette.primary,
  });

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      initialRating: rating,
      minRating: 1,
      allowHalfRating: allowHalf,
      itemSize: size,
      ignoreGestures: readOnly,
      direction: Axis.horizontal,
      itemPadding: const EdgeInsets.symmetric(horizontal: 1),
      itemBuilder: (_, _) => Icon(
        Icons.star,
        color: color,
      ),
      onRatingUpdate: (value) {
        onChanged?.call(value);
      },
    );
  }
}
