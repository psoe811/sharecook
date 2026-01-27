import 'package:flutter/material.dart';
import '../../recipes/services/recipe_service.dart';
import '../../../models/recipe.dart';
import 'hero_recipe_layout.dart';

/// Hero section displayed at the top of the homepage.
///
/// This section highlights the most recently added recipe and serves as a
/// visual entry point into the app. The data is loaded asynchronously from
/// the backend and rendered using [HeroRecipe].
///
/// ## Behavior
/// - While loading, a progress indicator is shown.
/// - On error, a simple error message is displayed.
/// - If no recipe is available, the section is hidden.
class HomeHeroSection extends StatelessWidget {
  /// Creates the home hero section.
  const HomeHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Recipe?>(
      future: RecipeService().getLatestRecipe(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text('Fehler beim Laden: ${snapshot.error}'),
          );
        }

        final recipe = snapshot.data;
        if (recipe == null) return const SizedBox.shrink();

        return HeroRecipe(recipe: recipe);
      },
    );
  }
}
