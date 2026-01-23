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

class RecipeService {
  final supabase = Supabase.instance.client;
  final nutritionService = NutritionService();

 
  // Create Recipe 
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

      // Save in Supabase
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

  // update Recipe 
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
  
  // Get single recipe 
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
 
  // get recipe of user 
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

  // Delete recipe
  Future<void> deleteRecipe(String id) async {
    try {
      await supabase.from('recipes').delete().eq('id', id);
      debugPrint('Deleted recipe: $id');
    } catch (e) {
      debugPrint('Error deleting recipe: $e');
      rethrow;
    }
  }
  
  // upload image 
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

  // Gets all recipes with pagination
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

  // Search recipes by name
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

  // Lädt Rezepte für die Homepage (z.B. Top-Rezepte)
  Future<List<Recipe>> getRecipes({int limit = 3}) async {
    final response = await supabase
        .from('recipes')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);

    final list = (response as List<dynamic>);
    return list.map((e) => Recipe.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Recipe>> getTopRecipes({int limit = 3}) async {
    try {
      final res = await supabase
          .from('top_recipes_view')
          .select()
          .limit(limit);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching top recipes: $e');
      return [];
    }
  }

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


  // Schnell & einfach: <= 30 min und easy+medium
  Future<List<Recipe>> getQuickAndEasyRecipes({int limit = 4}) async {
    try {
      // PostgREST filter: cook_hours == 0 AND cook_minutes <= 30
      // + challenge IN (easy, medium)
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


  // get recipes by category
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
      
      return res
        .map<Recipe>((row) => Recipe.fromJson(row['recipe']))
        .toList();
    } catch (e) {
      throw Exception('Failed to load category recipes. Please try again later.');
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

  Future<List<Recipe>> getRecipesFiltered({
    required Set<my.Category> categories,
    required TimeBucket timeBucket,
    ChallengeLevel? difficulty,
    required RecipeSort sort,
    required int limit,
    required int offset,
  }) async {
    try {
      // OR-Teile nur sammeln (damit wir .or(...) nur anwenden, wenn nötig)
      final orParts = <String>[];

      if (categories.isNotEmpty) {
        orParts.addAll(categories.map((c) => 'categories.cs.{${c.name}}'));
      }

      orParts.addAll(_timeTermsForBucket(timeBucket));

      // Start: select() nur einmal
      final base = supabase.from('recipes').select();

      // Schwierigkeit (AND) => wir hängen sie als eq an,
      // aber ohne variable-reassign typ chaos:
      final withDifficulty = difficulty == null
          ? base
          : base.eq('challenge', difficulty.name);

      // Optional OR (nur wenn aktiv)
      final withOr = orParts.isEmpty
          ? withDifficulty
          : withDifficulty.or(orParts.join(','));

      // Sortierung
      final withSort = switch (sort) {
      RecipeSort.newest =>
        withOr.order('created_at', ascending: false),

      RecipeSort.fastest || RecipeSort.timeAsc =>
        withOr
          .order('cook_hours', ascending: true)
          .order('cook_minutes', ascending: true),

      RecipeSort.timeDesc =>
        withOr
          .order('cook_hours', ascending: false)
          .order('cook_minutes', ascending: false),

      RecipeSort.nameAsc =>
        withOr.order('name', ascending: true),

      RecipeSort.nameDesc =>
        withOr.order('name', ascending: false),

      RecipeSort.difficultyAsc =>
        withOr.order('challenge', ascending: true),

      RecipeSort.difficultyDesc =>
        withOr.order('challenge', ascending: false),

      RecipeSort.ratingAsc =>
        withOr.order('rating', ascending: true),

      RecipeSort.ratingDesc =>
        withOr.order('rating', ascending: false),
    };


      // Pagination
      final res = await withSort.range(offset, offset + limit - 1);

      return (res as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching filtered recipes: $e');
      return [];
    }

  }


  List<String> _timeTermsForBucket(TimeBucket bucket) {
    switch (bucket) {
      case TimeBucket.any:
        return const [];

      case TimeBucket.le15:
        return const [
          'and(cook_hours.eq.0,cook_minutes.lte.15)',
        ];

      case TimeBucket.le30:
        return const [
          'and(cook_hours.eq.0,cook_minutes.lte.30)',
        ];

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

  Future<bool> hasNextRecipesFiltered({
    required Set<my.Category> categories,
    required TimeBucket timeBucket,
    required ChallengeLevel? difficulty,
    required RecipeSort sort,
    required int limit,
    required int offset,
  }) async {
    // Wir fragen exakt 1 Element hinter der aktuellen Page an.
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

      var q = supabase
          .from('recipes')
          .select('id'); // 👈 nur ID, minimal payload

      if (difficulty != null) {
        q = q.eq('challenge', difficulty.name);
      }

      if (orParts.isNotEmpty) {
        q = q.or(orParts.join(','));
      }

      // 🔑 Trick:
      // wir holen NUR das letzte Element
      const probeSize = 1000;

      final res = await q.range(0, probeSize - 1);

      if ((res as List).length < probeSize) {
        // weniger als probeSize => das ist die echte Anzahl
        return res.length;
      }

      // sonst: wir iterieren blockweise weiter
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

      return (res as List)
          .map((e) => Recipe.fromJson(e['recipe']))
          .toList();
    } catch (e) {
      debugPrint('Error fetching filtered recipes (RPC): $e');
      return [];
    }
  }
}

final recipeProvider = FutureProvider.family<Recipe?, String>((ref, id) async {
    return RecipeService().getRecipeById(id);
  });



