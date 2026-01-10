import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/recipe.dart';

class FavoritesService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Recipe>> getFavorites({
    required String userId,
    required int limit,
    required int offset,
    String? sort,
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

  String _mapSortToParam(String? sort) {
    switch (sort) {
      case 'name_asc':
        return 'name_asc';
      case 'name_desc':
        return 'name_desc';
      case 'time_asc':
        return 'time_asc';
      case 'time_desc':
        return 'time_desc';
      case 'difficulty':
        return 'difficulty_asc';
      case 'difficulty_asc':
        return 'difficulty_asc';
      case 'difficulty_desc':
        return 'difficulty_desc';
      case 'rating_asc':
        return 'rating_asc';
      case 'rating_desc':
        return 'rating_desc';
      case 'created_at_asc':
        return 'created_at_asc';
      case 'created_at_desc':
        return 'created_at_desc';
      default:
        return 'created_at_desc'; 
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
