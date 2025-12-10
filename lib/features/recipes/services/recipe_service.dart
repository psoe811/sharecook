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
}
