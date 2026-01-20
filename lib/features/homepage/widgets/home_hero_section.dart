import 'package:flutter/material.dart';
import '../../recipes/services/recipe_service.dart';
import '../../../models/recipe.dart';
import 'hero_recipe_layout.dart';

class HomeHeroSection extends StatelessWidget {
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
