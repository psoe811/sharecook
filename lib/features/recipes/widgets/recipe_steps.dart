import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/recipe.dart';

/// A widget that displays recipe preparation steps in a numbered list format.
///
/// This widget presents cooking instructions in a clear, visually organized
/// manner with numbered steps. Each step is displayed with:
/// - A prominent orange circle containing the step number
/// - The step description text with proper formatting and spacing
/// - Consistent vertical separation between steps
///
/// The widget uses a vertically scrollable layout (when needed) and
/// is optimized for readability with justified text and appropriate line height.
///
/// Example usage:
/// ```dart
/// RecipeSteps(recipe: recipe)
/// ```
class RecipeSteps extends StatelessWidget {
  /// The recipe object containing preparation steps to display.
  ///
  /// Must not be null. The [recipe.steps] property should contain
  /// a list of string instructions for preparing the recipe.
  final Recipe recipe;

  /// Creates a [RecipeSteps] widget.
  ///
  /// The [recipe] parameter is required.
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeSteps({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        const Text(
          "Zubereitung",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 20),

        // Steps list
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipe.steps.length,
          separatorBuilder: (_, _) => const SizedBox(height: 18),
          itemBuilder: (context, index) {
            // Convert 0-based index to 1-based step numbers
            final stepNumber = index + 1;
            final stepText = recipe.steps[index];

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step number circle
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppPalette.primary,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "$stepNumber",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppPalette.white
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // Step description
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Text(
                      stepText,
                      textAlign: TextAlign.justify,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

