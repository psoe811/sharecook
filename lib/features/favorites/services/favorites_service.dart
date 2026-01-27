import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/recipe.dart';
import '../../recipes/state/recipe_filter_state.dart';

/// Service for managing user favorite recipes.
///
/// Handles all operations related to the favorites (Merkliste) functionality:
/// - Retrieving paginated and sorted favorite recipes
/// - Adding/removing recipes from favorites
/// - Checking if a recipe is in user's favorites
///
/// All operations interact with the Supabase `favorites` table and use
/// database functions for complex queries.
class FavoritesService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Retrieves paginated and sorted favorite recipes for a user.
  ///
  /// Uses the Supabase RPC function `get_sorted_favorites` to fetch
  /// recipes with various sorting options. The function returns recipes
  /// along with their complete data.
  ///
  /// [userId]: ID of the authenticated user
  /// [limit]: Maximum number of recipes to return per page
  /// [offset]: Number of recipes to skip (for pagination)
  /// [sort]: Sorting criteria for the recipes
  ///
  /// Returns: List of [Recipe] objects from user's favorites
  /// Throws: Exception if the database query fails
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

  /// Maps [RecipeSort] enum values to database sort parameter strings.
  ///
  /// Converts the frontend sorting enum to the corresponding database
  /// sort parameter expected by the `get_sorted_favorites` RPC function.
  ///
  /// [sort]: Frontend sorting enum value
  /// Returns: Database sort parameter string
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

  /// Adds a recipe to the user's favorites.
  ///
  /// Inserts a record into the `favorites` table linking the user and recipe.
  ///
  /// [userId]: ID of the authenticated user
  /// [recipeId]: ID of the recipe to add to favorites
  Future<void> addToFavorites({
    required String userId,
    required String recipeId,
  }) async {
    await _client.from('favorites').insert({
      'user_id': userId,
      'recipe_id': recipeId,
    });
  }

  /// Removes a recipe from the user's favorites.
  ///
  /// Deletes the corresponding record from the `favorites` table.
  ///
  /// [userId]: ID of the authenticated user
  /// [recipeId]: ID of the recipe to remove from favorites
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

  /// Checks if a recipe is in the user's favorites.
  ///
  /// Queries the `favorites` table to see if a user-recipe relationship exists.
  ///
  /// [userId]: ID of the authenticated user
  /// [recipeId]: ID of the recipe to check
  ///
  /// Returns: `true` if the recipe is in user's favorites, `false` otherwise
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
