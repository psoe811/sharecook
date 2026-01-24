import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/recipe.dart';
import '../../shopping_list/providers/shopping_list_provider.dart';
import '../../../shared/auth_helper.dart';

/// A widget that displays and manages recipe ingredients with serving size adjustments.
///
/// This widget provides an interactive ingredients list with the following features:
/// - Adjustable serving size (1-20 people)
/// - Checkable ingredients with visual strikethrough
/// - Dynamic ingredient quantity scaling based on servings
/// - "Add to shopping list" functionality
/// - Authentication-gated actions
///
/// The widget automatically recalculates ingredient amounts when the serving
/// size changes and allows users to mark ingredients as checked (e.g., already available).
/// Unchecked ingredients can be added to the shopping list with one click.
///
/// Example usage:
/// ```dart
/// RecipeServingsIngredients(recipe: recipe)
/// ```
class RecipeServingsIngredients extends ConsumerStatefulWidget {
  /// The recipe object containing ingredient information.
  ///
  /// Must not be null. Provides the base ingredient list and default serving size.
  final Recipe recipe;

  /// Creates a [RecipeServingsIngredients] widget.
  ///
  /// The [recipe] parameter is required.
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeServingsIngredients({super.key, required this.recipe});

  @override
  ConsumerState<RecipeServingsIngredients> createState() =>
      _RecipeServingsIngredientsState();
}

/// The state class for [RecipeServingsIngredients].
///
/// Manages:
/// - Current serving size state
/// - Checked/unchecked state for each ingredient
/// - Ingredient quantity scaling calculations
/// - Shopping list integration
/// - User authentication for protected actions
class _RecipeServingsIngredientsState extends ConsumerState<RecipeServingsIngredients> {
  /// Current number of servings for the recipe.
  ///
  /// Defaults to the recipe's original serving size.
  /// Can be adjusted between 1 and 20 using the increment/decrement buttons.
  late int servings;

  /// Tracks which ingredients are checked (marked as available).
  ///
  /// Each boolean corresponds to an ingredient in the recipe.
  /// `true` = ingredient is checked/strikethrough
  /// `false` = ingredient is unchecked/active
  late List<bool> checked;

  /// Primary orange color used throughout the widget for consistency.
  ///
  /// Extracted from [AppPalette.primary] for convenience.
  final Color orange = AppPalette.primary;

  @override
  void initState() {
    super.initState();
    // Initialize servings to recipe's default
    servings = widget.recipe.serves;
    // Initialize all ingredients as unchecked
    checked = List<bool>.filled(widget.recipe.ingredients.length, false);
  }

  /// Calculates the scaled amount of an ingredient based on current servings.
  ///
  /// Uses the formula: `scaled = original * (current servings / original servings)`
  /// to maintain proper ingredient proportions when adjusting serving size.
  ///
  /// - [amount]: The original ingredient amount from the recipe
  ///
  /// Returns a [double] representing the scaled ingredient amount.
  double scaledAmount(double amount) {
    return amount * servings / widget.recipe.serves;
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Serving size selector row
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text(
              "Zutaten für...",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(width: 20),

            /// Serving size selector
            Container(
              decoration: BoxDecoration(
                color: orange,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4.00, vertical: 2.00),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Decrease button (-)
                  IconButton(
                    onPressed: servings > 1
                        ? () => setState(() => servings--)
                        : null,
                    icon: const Icon(Icons.remove, color: AppPalette.white, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  
                  // Current servings value and label
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        // Number of servings
                        Text(
                          '$servings',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.normal,
                            color: AppPalette.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        // "Persons" label
                        const Text(
                          'Personen',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.normal,
                            color: AppPalette.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Increase button (+)
                  IconButton(
                    onPressed: servings < 20
                        ? () => setState(() => servings++)
                        : null,
                    icon: const Icon(Icons.add, color: AppPalette.white, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Ingredients list
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: widget.recipe.ingredients.length,
          itemBuilder: (context, index) {
            final ingredient = widget.recipe.ingredients[index];
            
            // Calculate scaled amount
            final double amount = scaledAmount(ingredient.amount);
            final String amountStr =
                amount % 1 == 0 ? amount.toInt().toString() : amount.toStringAsFixed(1);

            final bool isChecked = checked[index];

            final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  // Custom circular checkbox
                  InkWell(
                    onTap: () {
                      setState(() => checked[index] = !isChecked);
                    },
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: orange,
                          width: 2,
                        ),
                        color: isChecked ? orange : Colors.transparent,
                      ),
                      child: isChecked
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppPalette.white,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Ingredient text with strikethrough when checked
                  Expanded(
                    child: Text(
                      "$amountStr ${ingredient.unit.displayName} ${ingredient.name}",
                      style: TextStyle(
                        fontSize: 16,
                        color: isChecked ?AppPalette.grey400 
                        : isDarkTheme ?
                        AppPalette.grey25 :
                        AppPalette.black, 
                        decoration: isChecked
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),

        // "Add to shopping list" button
        SizedBox(
          width: 390,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: AppPalette.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text(
              "Zur Einkaufsliste hinzufügen",
              style: TextStyle(fontSize: 16),
            ),
            onPressed: () {
              () async {
                // Check authentication
                if (!(await AuthHelper.ensureLoggedIn(context, ref))) return;
                
                // Get shopping list provider
                final notifier = ref.read(shoppingListProvider.notifier);

                // Add all unchecked ingredients to shopping list
                for (int i = 0; i < checked.length; i++) {
                  if (!checked[i]) {
                    final ingredient = widget.recipe.ingredients[i];

                    notifier.addOrMerge(
                      name: ingredient.name,
                      amount: scaledAmount(ingredient.amount),
                      unit: ingredient.unit,
                    );
                  }
                }

                // Show success message
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Zur Einkaufsliste hinzugefügt"),
                    backgroundColor: AppPalette.success, 
                  ),
                );
              }();
            },
          ),
        ),
      ],
    );
  }
}

