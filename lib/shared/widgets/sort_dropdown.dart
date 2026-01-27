import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../features/recipes/state/recipe_filter_state.dart';

/// A dropdown widget for selecting recipe sorting criteria.
///
/// This widget provides a user-friendly interface for selecting how recipes
/// should be sorted in listings. It supports both desktop and mobile layouts
/// with appropriate sizing and styling for each platform.
///
/// Available sorting options:
/// - By cooking time (fastest)
/// - By creation date (newest)
/// - By name (ascending/descending)
/// - By difficulty level (ascending/descending)
/// - By cooking time (ascending/descending)
/// - By rating (ascending/descending)
///
/// The widget adapts to both light and dark themes and provides
/// proper visual feedback for the selected option.
///
/// Example usage:
/// ```dart
/// SortDropdown(
///   value: currentSort,
///   isDesktop: isDesktop,
///   onChanged: (newSort) => updateSort(newSort),
/// )
/// ```
class SortDropdown extends StatelessWidget {
  /// The currently selected sorting criteria.
  ///
  /// Determines which option is highlighted in the dropdown.
  final RecipeSort value;

  /// Whether the dropdown should use desktop-optimized styling.
  ///
  /// When `true`, uses larger padding and font sizes suitable for desktop.
  /// When `false`, uses more compact styling for mobile devices.
  final bool isDesktop;

  /// Callback triggered when the user selects a new sorting option.
  ///
  /// Provides the newly selected [RecipeSort] value.
  /// Not called if the selection is cancelled or if `null` is selected.
  final ValueChanged<RecipeSort> onChanged;

  /// Creates a [SortDropdown] widget.
  ///
  /// - [value]: Required, the currently selected sort option
  /// - [isDesktop]: Required, determines desktop vs mobile styling
  /// - [onChanged]: Required, callback for selection changes
  /// - [key]: Widget key, forwarded to superclass constructor
  const SortDropdown({
    super.key,
    required this.value,
    required this.isDesktop,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Determine theme for adaptive colors
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark; 
    return DropdownButton<RecipeSort>(
      // Hint/placeholder text when no value is selected
      value: value,
      hint: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 30 : 10,
        ),
        child: Text(
          'Sortieren',
          style: TextStyle(
            fontSize: isDesktop ? 16 : 14,
            color: isDarkTheme ? AppPalette.grey50: AppPalette.grey600,
          ),
        ),
      ),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      // Theme-adaptive dropdown styling
      dropdownColor: isDarkTheme ? AppPalette.grey870: AppPalette.white01,
      borderRadius: BorderRadius.circular(12),
      elevation: 8,
      menuMaxHeight: 300,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 0 : 5,
      ),
      style: TextStyle(
        fontSize: isDesktop ? 16 : 14,
        color: isDarkTheme? AppPalette.grey25: AppPalette.black,
      ),
      // Available sorting options
      items: const [
        DropdownMenuItem(value: RecipeSort.fastest, child: Text('Schnellste')),
        DropdownMenuItem(value: RecipeSort.newest, child: Text('Neueste')),
        DropdownMenuItem(value: RecipeSort.nameAsc, child: Text('Name ↑')),
        DropdownMenuItem(value: RecipeSort.nameDesc, child: Text('Name ↓')),
        DropdownMenuItem(value: RecipeSort.difficultyAsc, child: Text('Schwierigkeit ↑')),
        DropdownMenuItem(value: RecipeSort.difficultyDesc, child: Text('Schwierigkeit ↓')),
        DropdownMenuItem(value: RecipeSort.timeAsc, child: Text('Kochzeit ↑')), 
        DropdownMenuItem(value: RecipeSort.timeDesc, child: Text('Kochzeit ↓')),
        DropdownMenuItem(value: RecipeSort.ratingAsc, child: Text('Bewertung ↑')),
        DropdownMenuItem(value: RecipeSort.ratingDesc, child: Text('Bewertung ↓')), 
      ],
    );
  }
}
