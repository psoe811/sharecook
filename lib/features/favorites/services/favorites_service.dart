import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/recipe.dart';

class FavoritesService {
  final SupabaseClient _client = Supabase.instance.client;

  // Get a list of the user's favorite recipes (Favorites)
  Future<List<Recipe>> getFavorites({
    required String userId,
    required int limit,
    required int offset,
    String? sort,
  }) async {
    final res = await _client
        .from('favorites')
        .select('created_at, recipes(*)')
        .eq('user_id', userId)
        .range(offset, offset + limit - 1)
        .order('created_at', ascending: false);

    final items = res
        .map<Recipe>((row) => Recipe.fromJson(row['recipes']))
        .toList();

    switch (sort) {
      case 'name_asc':
        items.sort((a, b) => a.name.compareTo(b.name));
        break;

      case 'name_desc':
        items.sort((a, b) => b.name.compareTo(a.name));
        break;

      case 'difficulty':
        items.sort((a, b) => a.challenge.index.compareTo(b.challenge.index));
        break;


      case 'time':
        items.sort((a, b) {
          final ta = a.cookHours * 60 + a.cookMinutes;
          final tb = b.cookHours * 60 + b.cookMinutes;
          return ta.compareTo(tb);
        });
        break;
    }

    return items;
  }

  // Add recipe to Favorites
  Future<void> addToFavorites({
    required String userId,
    required String recipeId,
  }) async {
    await _client.from('favorites').insert({
      'user_id': userId,
      'recipe_id': recipeId,
    });
  }

  // Remove recipe from Favorites
  Future<void> removeFromFavorites(
    String userId,
    String recipeId,
  ) async {
    await _client
        .from('favorites')
        .delete()
        .eq('user_id', userId)
        .eq('recipe_id', recipeId);
  }

  // Check if there is a recipe in Favorites
  Future<bool> isFavorite({
    required String userId,
    required String recipeId,
  }) async {
    final res = await _client
        .from('favorites')
        .select('id')
        .eq('user_id', userId)
        .eq('recipe_id', recipeId)
        .maybeSingle();

    return res != null;
  }
}
