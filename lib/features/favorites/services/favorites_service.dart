import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/recipe.dart';
import '../../recipes/state/recipe_filter_state.dart';

class FavoritesService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Recipe>> getFavorites({
    required String userId,
    required int limit,
    required int offset,
    required RecipeSort sort,
  }) async {
    String sortParam = _mapSortToParam(sort);

    try {
      final res = await _client.rpc(
        'get_sorted_favorites',
        params: {
          'p_user_id': userId,
          'p_limit': limit,
          'p_offset': offset,
          'p_sort_type': sortParam,
        },
      );

       final items = res
        .map<Recipe>((row) {
          return Recipe.fromJson(row['recipe']);
        })
        .toList();
      return items;
    } catch (e) {
        throw Exception('Failed to load favorites. Please try again later.');
    }
  }

  String _mapSortToParam(RecipeSort sort) {
    switch (sort) {
      case RecipeSort.newest:
        return 'created_at_desc';
      case RecipeSort.fastest:
        return 'time_asc';

      case RecipeSort.nameAsc:
        return 'name_asc';
      case RecipeSort.nameDesc:
        return 'name_desc';

      case RecipeSort.difficultyAsc:
        return 'difficulty_asc';
      case RecipeSort.difficultyDesc:
        return 'difficulty_desc';

      case RecipeSort.timeAsc:
        return 'time_asc';
      case RecipeSort.timeDesc:
        return 'time_desc';

      case RecipeSort.ratingAsc:
        return 'rating_asc';
      case RecipeSort.ratingDesc:
        return 'rating_desc';
    }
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
