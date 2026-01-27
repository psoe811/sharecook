import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../../../models/recipe.dart';
import '../../../models/ingredient.dart';
import '../../../models/nutrition.dart';
import '../../../shared/enums/challenge_level.dart';
import '../../../features/recipes/services/nutrition_service.dart';
import '../../../shared/enums/category_type.dart' as my;
import '../../recipes/state/recipe_filter_state.dart';

/// Service layer for all recipe-related Supabase operations.
///
/// This class acts as the main abstraction between the UI and the Supabase
/// backend. It provides CRUD operations (create/update/delete), image upload,
/// homepage queries (top/fresh/quick), category queries, and filter/sort based
/// recipe discovery.
///
/// ## Responsibilities
/// - Create, update, delete and fetch recipes
/// - Upload recipe images to Supabase Storage and return public URLs
/// - Search recipes by name
/// - Load recipes for sections such as "Top", "Fresh", and "Quick & Easy"
/// - Provide filtering + sorting + pagination (both client-side query and RPC)
///
/// Supabase access is done via [Supabase.instance.client].
class RecipeService {
  /// Supabase client instance used for database queries and storage operations.
  final supabase = Supabase.instance.client;

  /// Service used to calculate aggregated nutrition values for a recipe.
  final nutritionService = NutritionService();

  /// Creates a new recipe and stores it in the `recipes` table.
  ///
  /// The method calculates total [Nutrition] based on the provided [ingredients]
  /// using [nutritionService], then inserts the full recipe payload into Supabase.
  ///
  /// Parameters:
  /// - [title] Recipe title
  /// - [authorId] ID of the user creating the recipe
  /// - [serves] Number of servings
  /// - [hours] Cooking hours
  /// - [minutes] Cooking minutes
  /// - [difficulty] Difficulty level stored as string in the database
  /// - [ingredients] Ingredient list stored as JSON
  /// - [steps] Step-by-step instructions
  /// - [imageUrls] List of public image URLs
  /// - [comment] Optional author comment
  /// - [categories] List of selected categories
  ///
  /// Throws and rethrows errors if insertion fails.
  Future<void> createRecipe({
    required String title,
    required String authorId,
    required int serves,
    required int hours,
    required int minutes,
    required ChallengeLevel difficulty,
    required List<Ingredient> ingredients,
    required List<String> steps,
    required List<String> imageUrls,
    required String? comment,
    required List<my.Category> categories,
  }) async {
    try {
      final Nutrition nutrition =
          await nutritionService.calculateTotalNutrition(ingredients);

      final response = await supabase.from('recipes').insert({
        'name': title,
        'author_id': authorId,
        'serves': serves,
        'cook_hours': hours,
        'cook_minutes': minutes,
        'challenge': difficulty.name,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'steps': steps,
        'image_urls': imageUrls,
        'author_comment': comment,
        'categories': categories.map((c) => c.toJson()).toList(),
        'rating': 0.0,
        'nutrition': nutrition.toJson(),
      }).select();

      debugPrint('Inserted recipe: $response');
    } catch (e) {
      debugPrint('Error inserting recipe: $e');
      rethrow;
    }
  }

  /// Updates an existing recipe in the `recipes` table.
  ///
  /// Nutrition is either reused from [Recipe.nutrition] if present or recalculated
  /// from [Recipe.ingredients]. The update also writes an `updated_at` timestamp.
  ///
  /// Throws and rethrows errors if the update fails.
  Future<void> updateRecipe(Recipe recipe) async {
    try {
      final Nutrition nutrition = recipe.nutrition ??
          await nutritionService.calculateTotalNutrition(recipe.ingredients);

      await supabase.from('recipes').update({
        'name': recipe.name,
        'author_id': recipe.authorId,
        'serves': recipe.serves,
        'cook_hours': recipe.cookHours,
        'cook_minutes': recipe.cookMinutes,
        'challenge': recipe.challenge.name,
        'ingredients': recipe.ingredients.map((e) => e.toJson()).toList(),
        'steps': recipe.steps,
        'image_urls': recipe.imageUrls,
        'author_comment': recipe.authorComment,
        'categories': recipe.categories.map((c) => c.toJson()).toList(),
        'nutrition': nutrition.toJson(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', recipe.id);
    } catch (e) {
      debugPrint('Error updating recipe: $e');
      rethrow;
    }
  }

  /// Fetches a single recipe by its ID.
  ///
  /// Returns a [Recipe] if found, otherwise `null`.
  /// Errors are caught and logged to avoid crashing the UI.
  Future<Recipe?> getRecipeById(String id) async {
    try {
      final response =
          await supabase.from('recipes').select().eq('id', id).single();
      return Recipe.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching recipe by id: $e');
      return null;
    }
  }

  /// Loads recipes created by a specific user with pagination.
  ///
  /// Results are ordered by `created_at` descending.
  /// Returns an empty list on failure.
  Future<List<Recipe>> getRecipesByUser({
    required String userId,
    int limit = 9,
    int offset = 0,
  }) async {
    try {
      final res = await supabase
          .from('recipes')
          .select()
          .eq('author_id', userId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching user recipes: $e');
      return [];
    }
  }

  /// Deletes a recipe by its ID.
  ///
  /// This removes the database record. If you store images in Supabase Storage,
  /// note that this method does not delete storage objects.
  Future<void> deleteRecipe(String id) async {
    try {
      await supabase.from('recipes').delete().eq('id', id);
      debugPrint('Deleted recipe: $id');
    } catch (e) {
      debugPrint('Error deleting recipe: $e');
      rethrow;
    }
  }

  /// Uploads an image file to Supabase Storage and returns a public URL.
  ///
  /// Images are stored inside the `recipes-images` bucket. The file name is built
  /// from a timestamp plus the original filename (spaces replaced).
  ///
  /// Returns the public URL generated by Supabase Storage.
  /// Throws and rethrows errors if upload fails.
  Future<String> uploadImage(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${file.name.replaceAll(" ", "_")}';

      final bucket = supabase.storage.from('recipes-images');

      await bucket.uploadBinary(
        fileName,
        bytes,
        fileOptions: const FileOptions(upsert: false),
      );

      final url = bucket.getPublicUrl(fileName);
      return url;
    } catch (e) {
      debugPrint('Error uploading image: $e');
      rethrow;
    }
  }

  /// Loads all recipes with basic pagination.
  ///
  /// Results are ordered by `created_at` descending.
  /// Returns an empty list on failure.
  Future<List<Recipe>> getAllRecipes({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final res = await supabase
          .from('recipes')
          .select()
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching all recipes: $e');
      return [];
    }
  }

  /// Searches recipes by name using a case-insensitive match.
  ///
  /// Uses Supabase PostgREST `ilike` on the `name` column and returns at most 20
  /// matches for performance reasons.
  Future<List<Recipe>> searchRecipes(String query) async {
    try {
      final res = await supabase
          .from('recipes')
          .select()
          .ilike('name', '%$query%')
          .limit(20);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error searching recipes: $e');
      return [];
    }
  }

  /// Loads a small number of recipes used by homepage sections.
  ///
  /// This is a simple "latest recipes" query ordered by `created_at`.
  Future<List<Recipe>> getRecipes({int limit = 3}) async {
    final response = await supabase
        .from('recipes')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);

    final list = (response as List<dynamic>);
    return list.map((e) => Recipe.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Loads top-rated recipes from a database view.
  ///
  /// Uses `top_recipes_view` which is expected to contain precomputed top recipes
  /// (e.g., based on rating and time range).
  Future<List<Recipe>> getTopRecipes({int limit = 3}) async {
    try {
      final res = await supabase.from('top_recipes_view').select().limit(limit);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching top recipes: $e');
      return [];
    }
  }

  /// Loads the newest recipes in pages (used for "Fresh recipes").
  ///
  /// Uses range-based pagination for stable ordering.
  Future<List<Recipe>> getFreshRecipes({
    required int limit,
    required int offset,
  }) async {
    try {
      final res = await supabase
          .from('recipes')
          .select()
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching fresh recipes: $e');
      return [];
    }
  }

  /// Loads "Quick & Easy" recipes (<= 30 minutes, difficulty easy/medium).
  ///
  /// Filtering is done server-side using PostgREST conditions.
  Future<List<Recipe>> getQuickAndEasyRecipes({int limit = 4}) async {
    try {
      final res = await supabase
          .from('recipes')
          .select()
          .eq('cook_hours', 0)
          .lte('cook_minutes', 30)
          .inFilter('challenge', ['easy', 'medium'])
          .order('created_at', ascending: false)
          .limit(limit);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching quick & easy recipes: $e');
      return [];
    }
  }

  /// Loads recipes by category with pagination.
  ///
  /// Uses `contains('categories', [category.name])` to match JSON/array-based
  /// category storage.
  Future<List<Recipe>> getRecipesByCategory({
    required my.Category category,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final res = await supabase
          .from('recipes')
          .select()
          .contains('categories', [category.name])
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching recipes by category: $e');
      return [];
    }
  }

  /// Loads category recipes using an RPC for server-side sorting and pagination.
  ///
  /// Calls the Supabase PostgreSQL function `get_sorted_category_recipes`.
  /// Sorting is controlled by [RecipeSort] mapped via [_mapSortToParam].
  ///
  /// Throws a generic exception to allow the UI to show a user-friendly message.
  Future<List<Recipe>> getRecipesByCategorySorted({
    required String category,
    required int limit,
    required int offset,
    required RecipeSort sort,
  }) async {
    final sortParam = _mapSortToParam(sort);

    try {
      final res = await supabase.rpc(
        'get_sorted_category_recipes',
        params: {
          'p_category': category,
          'p_limit': limit,
          'p_offset': offset,
          'p_sort_type': sortParam,
        },
      );

      return res.map<Recipe>((row) => Recipe.fromJson(row['recipe'])).toList();
    } catch (e) {
      throw Exception('Failed to load category recipes. Please try again later.');
    }
  }

  /// Maps the UI sort selection [RecipeSort] to a backend/RPC sort parameter.
  ///
  /// The returned string is used by SQL/RPC functions to decide ordering.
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

  /// Loads recipes using a client-side filter query (PostgREST).
  ///
  /// This method builds a combined query based on:
  /// - category OR conditions
  /// - time bucket constraints
  /// - optional difficulty constraint (AND)
  /// - sorting
  /// - range-based pagination
  ///
  /// Returns an empty list on failure.
  Future<List<Recipe>> getRecipesFiltered({
    required Set<my.Category> categories,
    required TimeBucket timeBucket,
    ChallengeLevel? difficulty,
    required RecipeSort sort,
    required int limit,
    required int offset,
  }) async {
    try {
      final orParts = <String>[];

      if (categories.isNotEmpty) {
        orParts.addAll(categories.map((c) => 'categories.cs.{${c.name}}'));
      }

      orParts.addAll(_timeTermsForBucket(timeBucket));

      final base = supabase.from('recipes').select();

      final withDifficulty =
          difficulty == null ? base : base.eq('challenge', difficulty.name);

      final withOr =
          orParts.isEmpty ? withDifficulty : withDifficulty.or(orParts.join(','));

      final withSort = switch (sort) {
        RecipeSort.newest => withOr.order('created_at', ascending: false),
        RecipeSort.fastest || RecipeSort.timeAsc => withOr
            .order('cook_hours', ascending: true)
            .order('cook_minutes', ascending: true),
        RecipeSort.timeDesc => withOr
            .order('cook_hours', ascending: false)
            .order('cook_minutes', ascending: false),
        RecipeSort.nameAsc => withOr.order('name', ascending: true),
        RecipeSort.nameDesc => withOr.order('name', ascending: false),
        RecipeSort.difficultyAsc => withOr.order('challenge', ascending: true),
        RecipeSort.difficultyDesc => withOr.order('challenge', ascending: false),
        RecipeSort.ratingAsc => withOr.order('rating', ascending: true),
        RecipeSort.ratingDesc => withOr.order('rating', ascending: false),
      };

      final res = await withSort.range(offset, offset + limit - 1);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching filtered recipes: $e');
      return [];
    }
  }

  /// Internal helper that returns OR-filter fragments for a given [TimeBucket].
  ///
  /// The fragments are used with PostgREST `.or(...)` to combine time filters
  /// with category selection.
  List<String> _timeTermsForBucket(TimeBucket bucket) {
    switch (bucket) {
      case TimeBucket.any:
        return const [];

      case TimeBucket.le15:
        return const ['and(cook_hours.eq.0,cook_minutes.lte.15)'];

      case TimeBucket.le30:
        return const ['and(cook_hours.eq.0,cook_minutes.lte.30)'];

      case TimeBucket.le60:
        return const [
          'cook_hours.eq.0',
          'and(cook_hours.eq.1,cook_minutes.eq.0)',
        ];

      case TimeBucket.gt60:
        return const [
          'cook_hours.gt.1',
          'and(cook_hours.eq.1,cook_minutes.gt.0)',
        ];
    }
  }

  /// Checks whether there are more results beyond the current page.
  ///
  /// The method queries exactly one element beyond the current offset.
  /// If a recipe exists, the next page is available.
  Future<bool> hasNextRecipesFiltered({
    required Set<my.Category> categories,
    required TimeBucket timeBucket,
    required ChallengeLevel? difficulty,
    required RecipeSort sort,
    required int limit,
    required int offset,
  }) async {
    final nextOffset = offset + limit;

    final res = await getRecipesFiltered(
      categories: categories,
      timeBucket: timeBucket,
      difficulty: difficulty,
      sort: sort,
      limit: 1,
      offset: nextOffset,
    );

    return res.isNotEmpty;
  }

  /// Counts recipes matching the active filters.
  ///
  /// This method performs a paged probe approach (chunks of `probeSize`) to
  /// approximate counting without using server-side `count` options.
  ///
  /// Returns `0` on failure.
  Future<int> countRecipesFiltered({
    required Set<my.Category> categories,
    required TimeBucket timeBucket,
    ChallengeLevel? difficulty,
  }) async {
    try {
      final orParts = <String>[];

      if (categories.isNotEmpty) {
        orParts.addAll(categories.map((c) => 'categories.cs.{${c.name}}'));
      }

      orParts.addAll(_timeTermsForBucket(timeBucket));

      var q = supabase.from('recipes').select('id');

      if (difficulty != null) {
        q = q.eq('challenge', difficulty.name);
      }

      if (orParts.isNotEmpty) {
        q = q.or(orParts.join(','));
      }

      const probeSize = 1000;

      final res = await q.range(0, probeSize - 1);

      if ((res as List).length < probeSize) {
        return res.length;
      }

      var offset = probeSize;
      var total = probeSize;

      while (true) {
        final next = await q.range(offset, offset + probeSize - 1);
        final count = (next as List).length;

        total += count;
        if (count < probeSize) break;

        offset += probeSize;
      }

      return total;
    } catch (e) {
      debugPrint('Error counting filtered recipes: $e');
      return 0;
    }
  }

  /// Loads the latest recipe based on `created_at`.
  ///
  /// Returns `null` if no recipe exists or on error.
  Future<Recipe?> getLatestRecipe() async {
    try {
      final res = await supabase
          .from('recipes')
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (res == null) return null;
      return Recipe.fromJson(res);
    } catch (e) {
      debugPrint('Error fetching latest recipe: $e');
      return null;
    }
  }

  /// Loads filtered recipes via a PostgreSQL RPC for server-side performance.
  ///
  /// Calls the Supabase function `get_sorted_recipes_filtered` which applies
  /// category/time/difficulty filters and sorting on the database level.
  ///
  /// This method is used by the recipe discovery page to avoid client-side
  /// filtering and to ensure consistent pagination.
  Future<List<Recipe>> getRecipesFilteredRPC({
    required Set<my.Category> categories,
    required TimeBucket timeBucket,
    ChallengeLevel? difficulty,
    required RecipeSort sort,
    required int limit,
    required int offset,
  }) async {
    final sortParam = _mapSortToParam(sort);
    final categoryList = categories.map((c) => c.name).toList();
    final difficultyParam = difficulty?.name;

    try {
      final res = await supabase.rpc(
        'get_sorted_recipes_filtered',
        params: {
          'p_categories': categoryList.isEmpty ? null : categoryList,
          'p_limit': limit,
          'p_offset': offset,
          'p_sort_type': sortParam,
          'p_time_bucket': timeBucket.name,
          'p_difficulty': difficultyParam,
        },
      );

      return (res as List).map((e) => Recipe.fromJson(e['recipe'])).toList();
    } catch (e) {
      debugPrint('Error fetching filtered recipes (RPC): $e');
      return [];
    }
  }
}

/// Riverpod provider that loads a single recipe by id.
///
/// This provider is commonly used by detail views to fetch the recipe data
/// asynchronously and reactively.
final recipeProvider = FutureProvider.family<Recipe?, String>((ref, id) async {
  return RecipeService().getRecipeById(id);
});
