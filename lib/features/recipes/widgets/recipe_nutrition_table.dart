import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/recipe.dart';

class RecipeNutritionTable extends StatelessWidget {
  final Recipe recipe;

  const RecipeNutritionTable({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final n = recipe.nutrition;

    if (n == null) {
      return const SizedBox.shrink(); 
    }
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    Color greyBackground = isDarkTheme ? AppPalette.grey870 : AppPalette.grey50;
    const Color dividerColor = Color(0xFFE0E0E0);

    final portion = recipe.serves > 0 ? recipe.serves.toDouble() : 1.0;

    // conversion to per serving
    final energy = n.energy / portion;
    final fat = n.fat / portion;
    final saturatedFat = n.saturatedFat / portion;
    final carbs = n.carbohydrates / portion;
    final sugar = n.sugar / portion;
    final protein = n.protein / portion;
    final salt = n.salt / portion;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: greyBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Nährwerte pro Portion",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 20),

          // Table
          _nutriRow("Energie", "${energy.toStringAsFixed(1)} kcal", dividerColor),
          _nutriRow("Fett gesamt", "${fat.toStringAsFixed(1)} g", dividerColor),
          _nutriRow("davon gesättigte Fettsäuren", "${saturatedFat.toStringAsFixed(1)} g", dividerColor),
          _nutriRow("Kohlenhydrate", "${carbs.toStringAsFixed(1)} g", dividerColor),
          _nutriRow("davon Zucker", "${sugar.toStringAsFixed(1)} g", dividerColor),
          _nutriRow("Eiweiß", "${protein.toStringAsFixed(1)} g", dividerColor),
          _nutriRow("Salz", "${salt.toStringAsFixed(2)} g", dividerColor, showDivider: false),
        ],
      ),
    );
  }

  //table line
  Widget _nutriRow(
    String name,
    String value,
    Color dividerColor, {
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 15,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (showDivider)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 1,
            color: dividerColor,
          ),
      ],
    );
  }
}

