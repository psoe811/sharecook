import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/recipe.dart';
import '../../recipes/pages/recipe_detail_page.dart';
import '../../../shared/constants.dart';

/// A widget that displays recommended recipes in a vertical list.
///
/// This widget fetches and displays the most recently created recipes
/// from the Supabase database. It's typically used in recipe detail pages
/// to show users other recipes they might be interested in.
///
/// Features:
/// - Fetches the 5 most recent recipes
/// - Displays recipe image, name, and rating
/// - Provides navigation to recipe detail pages
/// - Shows loading, error, and empty states
/// - Responsive touch targets with visual feedback
///
/// Example usage:
/// ```dart
/// const RecipeRecommended()
/// `
class RecipeRecommended extends StatefulWidget {
  /// Creates a [RecipeRecommended] widget.
  ///
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeRecommended({super.key});

  @override
  State<RecipeRecommended> createState() => _RecipeRecommendedState();
}

/// The state class for [RecipeRecommended].
///
/// Manages:
/// - Asynchronous loading of recommended recipes
/// - Error handling for failed data fetching
/// - State management for the FutureBuilder
class _RecipeRecommendedState extends State<RecipeRecommended> {
  /// Loads the 5 most recently created recipes from the database.
  /// This future is initialized in [initState] and used by the [FutureBuilder].
  late Future<List<Recipe>> _futureRecipes;

  @override
  void initState() {
    super.initState();
    _futureRecipes = _loadLastRecipes();
  }

  /// Loads the most recent recipes from the Supabase database.
  ///
  /// Queries the `recipes` table for the 5 most recently created recipes,
  /// ordered by creation date (newest first). Converts the JSON response
  /// to [Recipe] objects.
  ///
  /// Returns a [Future] that resolves to a list of [Recipe] objects.
  /// May throw exceptions if the database query fails.
  Future<List<Recipe>> _loadLastRecipes() async {
    final response = await Supabase.instance.client
        .from("recipes")
        .select("*")
        .order("created_at", ascending: false)
        .limit(5);

    return response.map<Recipe>((json) => Recipe.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Recipe>>(
      future: _futureRecipes,
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        // Error state
        if (snapshot.hasError) {
          return const Text("Fehler beim Laden der Rezepte");
        }

        final recipes = snapshot.data ?? [];
        // Empty state
        if (recipes.isEmpty) {
          return const Text("Keine Rezepte gefunden");
        }
        // Data loaded successfully
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                "Frische Rezepte",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(height: 8),
            // List of recommended recipes
            Column(
              children: recipes
                  .map((recipe) => _RecommendedItem(recipe: recipe))
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}

/// A private widget representing a single recommended recipe item.
///
/// Displays a recipe with:
/// - Thumbnail image
/// - Star rating
/// - Recipe name
/// - Tap navigation to recipe detail page
///
/// Uses [InkWell] for visual feedback when tapped.
class _RecommendedItem extends StatelessWidget {
  /// The recipe to display in this item.
  ///
  /// Contains all necessary information: image, name, rating, and ID
  /// for navigation.
  final Recipe recipe;

  /// Creates a [_RecommendedItem] widget.
  ///
  /// The [recipe] parameter is required.
  const _RecommendedItem({required this.recipe});

  @override
  Widget build(BuildContext context) {
    // Use first image if available, otherwise fallback to placeholder
    final imageUrl = recipe.imageUrls.isNotEmpty
        ? recipe.imageUrls.first
        : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/placeholder_recipe.jpg";

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipeDetailPage(recipeId: recipe.id),
          ),
        );
      },
      // Recipe thumbnail
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                imageUrl,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(width: 14),

            // Recipe info (rating and name)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Star rating
                  RatingBarIndicator(
                    rating: recipe.rating,
                    itemCount: 5,
                    itemSize: 20,
                    itemBuilder: (context, index) => const Icon(
                      Icons.star,
                      color: primaryOrange,
                    ),
                  ),

                  const SizedBox(height: 6),
                  // Recipe name
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

