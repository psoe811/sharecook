import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../models/recipe.dart';

class RecipeShareService {
  static const _baseUrl = 'https://sharecook.app/recipes';

  static Future<void> shareRecipe({
    required BuildContext context,
    required Recipe recipe,
  }) async {
    final recipeUrl = '$_baseUrl/${recipe.id}';

    final body =
        'Ich habe ein tolles Rezept gefunden:\n\n'
        '„${recipe.name}“\n\n'
        '🍽️ Jetzt auf ShareCook ansehen:\n'
        '$recipeUrl';

    await SharePlus.instance.share(
      ShareParams(
        text: body,
      ),
    );
  }
}
