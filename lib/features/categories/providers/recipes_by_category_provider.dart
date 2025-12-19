import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/recipes/services/recipe_service.dart';
import '../../../models/recipe.dart';
import '../../../shared/enums/category_type.dart' as my;

final recipeServiceProvider = Provider<RecipeService>((ref) {
  return RecipeService();
});

final recipesByCategoryProvider =
    FutureProvider.family<List<Recipe>, my.Category>((ref, category) {
  final service = ref.watch(recipeServiceProvider);
  return service.getRecipesByCategory(category: category);
});
