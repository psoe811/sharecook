import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../models/recipe.dart';
import 'time_formatter.dart';
import '../../core/theme/app_gradients.dart';
import 'rating_stars.dart';
import '../../../shared/widgets/challenge_level_icon.dart';

/// A comprehensive recipe card widget for displaying recipe summaries.
///
/// This widget presents a visually rich recipe card with:
/// - Recipe image with fallback placeholder
/// - Star rating display
/// - Recipe title with automatic truncation
/// - Cooking time and serving information
/// - Challenge level icon
/// - Optional edit/delete actions via popup menu
/// - Optional selection checkbox (for bulk operations)
/// - Interactive hover and tap effects
/// - Theme-adaptive colors and gradients
///
/// The card is fully interactive with visual feedback and can be
/// used in various contexts: recipe listings, favorites, search results, etc.
///
/// Example usage:
/// ```dart
/// RecipeCard(
///   recipe: recipe,
///   onOpen: () => openRecipeDetail(recipe.id),
///   onEdit: canEdit ? () => editRecipe(recipe.id) : null,
///   onDelete: canDelete ? () => deleteRecipe(recipe.id) : null,
/// )
/// ```
class RecipeCard extends StatelessWidget {
  /// The recipe data to display in the card.
  ///
  /// Contains all necessary information: images, name, ratings,
  /// cooking time, servings, and difficulty level.
  final Recipe recipe;

  /// Callback triggered when the card is tapped to open the recipe.
  ///
  /// Typically navigates to the recipe detail page.
  /// This is the primary action for the card.
  final VoidCallback onOpen;

  /// Optional callback for editing the recipe.
  ///
  /// If provided, shows an edit option in the popup menu.
  /// Typically navigates to the recipe editor.
  final VoidCallback? onEdit;

  /// Optional callback for deleting the recipe.
  ///
  /// If provided, shows a delete option in the popup menu.
  /// Typically shows a confirmation dialog before deletion.
  final VoidCallback? onDelete;

  /// Whether the card is in selectable mode (for bulk operations).
  ///
  /// When `true`, shows a checkbox in the top-left corner.
  /// Used in contexts like favorites management where multiple
  /// recipes can be selected for batch operations.
  final bool selectable;

  /// Whether the card is currently selected (only relevant when [selectable] is `true`).
  ///
  /// Controls the checked state of the selection checkbox.
  final bool selected;

   /// Callback for toggling selection (only relevant when [selectable] is `true`).
  ///
  /// Triggered when the selection checkbox is toggled.
  final VoidCallback? onSelectToggle;

  /// Optional custom font size for the recipe title.
  ///
  /// Allows overriding the default title font size for specific layouts.
  /// If `null`, uses the default size from the text style.
  final double? titleFontSize;

  /// Creates a [RecipeCard] widget.
  ///
  /// - [recipe]: Required, the recipe data to display
  /// - [onOpen]: Required, callback for opening the recipe
  /// - [onEdit]: Optional, callback for editing the recipe
  /// - [onDelete]: Optional, callback for deleting the recipe
  /// - [selectable]: Optional, enables selection mode (defaults to false)
  /// - [selected]: Optional, initial selection state (defaults to false)
  /// - [onSelectToggle]: Optional, callback for selection changes
  /// - [titleFontSize]: Optional, custom title font size
  /// - [key]: Widget key, forwarded to superclass constructor
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onOpen,
    this.onEdit,
    this.onDelete,
    this.selectable = false,
    this.selected = false,
    this.onSelectToggle,
    this.titleFontSize,
  });

  @override
  Widget build(BuildContext context) {
    // Use first image if available, otherwise fallback to placeholder
    final image = recipe.imageUrls.isNotEmpty
        ? recipe.imageUrls.first
        : 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/placeholder_recipe.jpg';
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        // Main card content
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(12),
            // Theme-adaptive hover effects
            hoverColor: isDarkTheme 
                ? AppPalette.white.withValues(alpha: 0.1) 
                : AppPalette.grey100,
            splashColor: AppPalette.primaryWithAlpha12,
            highlightColor: AppPalette.primaryWithAlpha16, 
            child: Container(
              padding: const EdgeInsets.only(bottom: 12), 
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: AppGradients.cardShared(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipe image with action menu
                  _buildImage(image),
                  const SizedBox(height: 10),

                  // Star rating
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: AppRating(
                      rating: recipe.rating,
                      size: 16,
                      readOnly: true,
                      allowHalf: true,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Title and metadata
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12), 
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                        children: [
                          _buildTitle(context),
                          _buildMeta(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Selection checkbox (only when selectable is true)
        if (selectable)
          Positioned(
            top: 8,
            left: 8,
            child: Checkbox(
              value: selected,
              onChanged: (_) => onSelectToggle?.call(),
            ),
          ),
      ],
    );
  }

  /// Builds the image section of the recipe card.
  ///
  /// Displays the recipe image with proper aspect ratio and error handling.
  /// Includes the action menu (edit/delete) in the top-right corner.
  ///
  /// - [image]: The URL of the image to display
  ///
  /// Returns a [Widget] containing the image with overlay actions.
  Widget _buildImage(String image) {
    return Stack(
      children: [
        // Recipe image
        ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(8),
            topRight: Radius.circular(8)
            ),
          child: AspectRatio(
            aspectRatio: 14 / 9,
            child: Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: AppPalette.grey200,
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restaurant, size: 40),
                      SizedBox(height: 4),
                      Text('Kein Bild', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Action menu (edit/delete)
        Positioned(
          top: 5,
          right: 5,
          child: _buildPopupMenu(),
        ),
      ],
    );
  }

  /// Builds the popup menu for edit/delete actions.
  ///
  /// Only shows the menu if at least one action callback is provided.
  /// Uses a circular container with a more-vert icon.
  ///
  /// Returns a [Widget] containing the action menu or an empty container.
  Widget _buildPopupMenu() {
    if (onEdit == null && onDelete == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: 28, 
      height: 28,
      decoration: BoxDecoration(
        color: AppPalette.whiteOpacity90,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppPalette.black, 
          width: 0.3,
        ),
      ),
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        iconSize: 20,
        icon: const Icon(Icons.more_vert, color: AppPalette.black),
        onSelected: (v) {
          if (v == 'edit') onEdit?.call();
          if (v == 'delete') onDelete?.call();
        },
        itemBuilder: (_) => [
          if (onEdit != null)
            const PopupMenuItem(
              value: 'edit',
              child: Text('Bearbeiten'),
            ),
          if (onDelete != null)
            const PopupMenuItem(
              value: 'delete',
              child: Text('Löschen'),
            ),
        ],
      ),
    );
  }

  /// Builds the recipe title section.
  ///
  /// Displays the recipe name with proper truncation and styling.
  /// Limited to 2 lines with ellipsis overflow.
  ///
  /// - [context]: The build context for theme access
  ///
  /// Returns a [Widget] containing the styled recipe title.
  Widget _buildTitle(BuildContext context) {
    return SizedBox(
      child: Text(
        recipe.name,
        textAlign: TextAlign.left,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: titleFontSize,
          height: 1.2,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  /// Builds the metadata section (cooking time, servings, difficulty).
  ///
  /// Displays key recipe information in a compact horizontal row.
  /// Uses theme-adaptive colors for proper contrast.
  ///
  /// - [context]: The build context for theme access
  ///
  /// Returns a [Widget] containing the metadata row.
  Widget _buildMeta(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final Color metaColor = isDarkTheme ? AppPalette.grey300 :AppPalette.grey500;
    return Row(
      children: [
        // Cooking time
        Icon(Icons.schedule, size: 14, color: metaColor),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            TimeFormatter.formatCookingTime(recipe.cookHours, recipe.cookMinutes),
            style: TextStyle(fontSize: 12, color: metaColor),
          ),
        ),
        // Servings
        Icon(Icons.people, size: 14, color: metaColor),
        const SizedBox(width: 4),
        Text(
          '${recipe.serves}',
          style: TextStyle(fontSize: 12,color: metaColor),
        ),
        const SizedBox(width: 8),
        // Difficulty level
        ChallengeLevelIcon(
          level: recipe.challenge,
          width: 30,
          height: 15,
        ),
      ],
    );
  }
}