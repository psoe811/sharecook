import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/models/recipe.dart';

class RecipeService {
  final supabase = Supabase.instance.client;

  Future<Recipe?> getRecipeById(String id) async {
    final response = await supabase
        .from('recipes')
        .select()
        .eq('id', id)
        .single();

    return Recipe.fromJson(response);
  }

  /// Lädt Rezepte für die Homepage (z.B. Top-Rezepte)
  /// Optional: später mit sort/filter verbessern.
  Future<List<Recipe>> getRecipes({int limit = 3}) async {
    final response = await supabase
        .from('recipes')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);

    final list = (response as List<dynamic>);
    return list.map((e) => Recipe.fromJson(e as Map<String, dynamic>)).toList();
  }
}
