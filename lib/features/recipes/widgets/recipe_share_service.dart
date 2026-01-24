import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../models/recipe.dart';

/// A service for sharing recipes via device-native sharing capabilities.
///
/// This service provides functionality to share recipe information
/// through the device's native sharing dialog. It generates a formatted
/// share message containing the recipe name and a direct URL to view
/// the recipe on the ShareCook platform.
///
/// The service uses the `share_plus` package to access platform-specific
/// sharing features, allowing users to share via messaging apps, email,
/// social media, or any other installed sharing targets.
///
/// Example usage:
/// ```dart
/// await RecipeShareService.shareRecipe(
///   context: context,
///   recipe: recipe,
/// );
/// ```
class RecipeShareService {
  /// The base URL for recipe pages on the ShareCook platform.
  ///
  /// Used to construct direct links to specific recipes.
  /// Format: `https://sharecook.app/recipes/{recipeId}`
  static const _baseUrl = 'https://sharecook.app/recipes';


  /// Shares a recipe using the device's native sharing dialog.
  ///
  /// Creates a formatted share message containing:
  /// - A personal introduction ("I found a great recipe:")
  /// - The recipe name in quotation marks
  /// - A fork and plate emoji (🍽️) for visual appeal
  /// - A direct URL to view the recipe on ShareCook
  ///
  /// The generated URL follows the pattern: `https://sharecook.app/recipes/{recipeId}`
  /// This allows recipients to directly access the recipe without searching.
  ///
  /// Platform Support:
  /// - iOS: Uses the native iOS share sheet
  /// - Android: Uses the Android Intent system
  /// - Web: Uses the Web Share API if available, falls back to copy-to-clipboard
  /// - Desktop: Varies by platform (may use system clipboard or other mechanisms)
  ///
  /// Error Handling:
  /// - On Web if Web Share API is unavailable, automatically falls back to clipboard
  /// - Other platforms: Uses platform-specific error handling from `share_plus`
  ///
  /// - [context]: The build context, used for platform-specific implementations
  /// - [recipe]: The recipe to share, must contain at least `id` and `name`
  ///
  /// Returns a [Future] that completes when the sharing action is finished.
  /// The future may throw exceptions if sharing fails (e.g., no sharing targets available).
  ///
  /// Example share message:
  /// ```
  /// I found a great recipe:
  ///
  /// „Spaghetti Carbonara“
  ///
  /// 🍽️ Now view on ShareCook:
  /// https://sharecook.app/recipes/abc123
  /// ```
  static Future<void> shareRecipe({
    required BuildContext context,
    required Recipe recipe,
  }) async {
    // Construct the recipe URL
    final recipeUrl = '$_baseUrl/${recipe.id}';
    
    // Format the share message
    final body =
        'Ich habe ein tolles Rezept gefunden:\n\n'
        '„${recipe.name}“\n\n'
        '🍽️ Jetzt auf ShareCook ansehen:\n'
        '$recipeUrl';

    // Share using the device's native sharing capabilities
    await SharePlus.instance.share(
      ShareParams(
        text: body,
      ),
    );
  }
}
