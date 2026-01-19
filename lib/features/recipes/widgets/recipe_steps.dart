import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/recipe.dart';

class RecipeSteps extends StatelessWidget {
  final Recipe recipe;

  const RecipeSteps({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Zubereitung",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 20),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipe.steps.length,
          separatorBuilder: (_, __) => const SizedBox(height: 18),
          itemBuilder: (context, index) {
            final stepNumber = index + 1;
            final stepText = recipe.steps[index];

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Orange circle with number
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

                // Step text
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

