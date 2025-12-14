import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/models/recipe.dart';
import '../../recipes/pages/recipe_detail_page.dart';
import '../../../shared/constants.dart';

class RecipeRecommended extends StatefulWidget {
  const RecipeRecommended({super.key});

  @override
  State<RecipeRecommended> createState() => _RecipeRecommendedState();
}

class _RecipeRecommendedState extends State<RecipeRecommended> {
  late Future<List<Recipe>> _futureRecipes;

  @override
  void initState() {
    super.initState();
    _futureRecipes = _loadLastRecipes();
  }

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
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Text("Fehler beim Laden der Rezepte");
        }

        final recipes = snapshot.data ?? [];

        if (recipes.isEmpty) {
          return const Text("Keine Rezepte gefunden");
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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

class _RecommendedItem extends StatelessWidget {
  final Recipe recipe;

  const _RecommendedItem({required this.recipe});

  @override
  Widget build(BuildContext context) {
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

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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

