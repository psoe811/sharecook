import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/recipe.dart';

/// A widget that displays nutritional information for a recipe in a table format.
///
/// This widget presents detailed nutrition facts per serving, including:
/// - Energy (calories)
/// - Total fat and saturated fat
/// - Carbohydrates and sugars
/// - Protein
/// - Salt
///
/// All values are calculated per serving based on the recipe's total nutrition
/// values divided by the number of servings. 
///
/// If the recipe has no nutrition data (`nutrition` is null), the widget
/// returns an empty [SizedBox.shrink()] to take up no space.
///
/// Example usage:
/// ```dart
/// RecipeNutritionTable(recipe: recipe)
/// ```
class RecipeNutritionTable extends StatelessWidget {
  /// The recipe object containing nutrition data to display.
  ///
  /// Must not be null. The [recipe.nutrition] property may be null,
  /// in which case no table is shown.
  final Recipe recipe;

  /// Creates a [RecipeNutritionTable] widget.
  ///
  /// The [recipe] parameter is required.
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeNutritionTable({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final n = recipe.nutrition;

    // Return empty widget if no nutrition data is available
    if (n == null) {
      return const SizedBox.shrink(); 
    }

    // Determine theme for background color
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    Color greyBackground = isDarkTheme ? AppPalette.grey870 : AppPalette.grey50;
    const Color dividerColor = Color(0xFFE0E0E0);

    // Calculate per-serving values
    final portion = recipe.serves > 0 ? recipe.serves.toDouble() : 1.0;

    // Convert total nutrition values to per-serving values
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
          // Table title
          const Text(
            "Nährwerte pro Portion",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 20),

          // Nutrition rows with dividers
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

  /// Builds a single nutrition table row with optional divider.
  ///
  /// Creates a row containing a nutrition label on the left and
  /// its corresponding value on the right. Includes a divider
  /// below the row (unless [showDivider] is false for the last row).
  ///
  /// - [name]: The nutrition label (e.g., "Energy", "Total fat")
  /// - [value]: The formatted nutrition value (e.g., "250 kcal", "15 g")
  /// - [dividerColor]: The color of the divider line
  /// - [showDivider]: Whether to show a divider below this row
  ///   (defaults to true, should be false for the last row)
  ///
  /// Returns a [Widget] representing a single nutrition table row.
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
            // Nutrition label
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 15,
                ),
              ),
            ),
            // Nutrition value
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        // Divider (except for last row)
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

