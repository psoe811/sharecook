import 'package:flutter/material.dart';
import 'package:input_quantity/input_quantity.dart';
import '../../../data/models/recipe.dart';
import '../../../data/models/ingredient.dart';

class RecipeServingsIngredients extends StatefulWidget {
  final Recipe recipe;

  const RecipeServingsIngredients({super.key, required this.recipe});

  @override
  State<RecipeServingsIngredients> createState() =>
      _RecipeServingsIngredientsState();
}

class _RecipeServingsIngredientsState extends State<RecipeServingsIngredients> {
  late int servings;
  late List<bool> checked;

  final Color orange = const Color(0xFFFF7A00);

  @override
  void initState() {
    super.initState();
    servings = widget.recipe.serves;
    checked = List<bool>.filled(widget.recipe.ingredients.length, false);
  }

  //Quantity recalculation
  double scaledAmount(double amount) {
    return amount * servings / widget.recipe.serves;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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

            /// Quantity Selector
            Container(
              decoration: BoxDecoration(
                color: orange,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4.00, vertical: 2.00),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Btn -
                  IconButton(
                    onPressed: servings > 1
                        ? () => setState(() => servings--)
                        : null,
                    icon: const Icon(Icons.remove, color: Colors.white, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  
                  // Value and text "Personen"
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$servings',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.normal,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Personen',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.normal,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Btn +
                  IconButton(
                    onPressed: servings < 20
                        ? () => setState(() => servings++)
                        : null,
                    icon: const Icon(Icons.add, color: Colors.white, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: widget.recipe.ingredients.length,
          itemBuilder: (context, index) {
            final ingredient = widget.recipe.ingredients[index];

            final double amount = scaledAmount(ingredient.amount);
            final String amountStr =
                amount % 1 == 0 ? amount.toInt().toString() : amount.toStringAsFixed(1);

            final bool isChecked = checked[index];

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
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
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // strikethrough text
                  Expanded(
                    child: Text(
                      "$amountStr ${ingredient.unit.displayName} ${ingredient.name}",
                      style: TextStyle(
                        fontSize: 16,
                        color: isChecked ? Colors.grey : Colors.black,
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

        SizedBox(
          width: 390,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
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
              final List<Ingredient> selected = [];

              for (int i = 0; i < checked.length; i++) {
                if (!checked[i]) {
                  selected.add(widget.recipe.ingredients[i]);
                }
              }

              // there is still a stub - here will be adding to the shopping list
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("added in Einkaufsliste")),
              );
            },
          ),
        ),
      ],
    );
  }
}

