import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../models/recipe.dart';
import '../../recipes/services/recipe_service.dart';
import '../../../shared/widgets/recipe_card.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

/// Homepage section displaying the top-rated recipes of the week.
///
/// This section fetches a small, fixed number of top recipes and presents them
/// in a responsive grid. The section title acts as a call-to-action and
/// navigates to the full recipe list with a predefined "top" filter preset.
///
/// ## Features
/// - Asynchronous loading of top recipes
/// - Responsive grid layout (desktop vs. mobile)
/// - Hover feedback on the section title (desktop)
/// - Navigation to the recipe overview page with preset filters applied
class TopRecipesSection extends ConsumerStatefulWidget {
  /// Creates the "Top Recipes" homepage section.
  const TopRecipesSection({super.key});

  @override
  ConsumerState<TopRecipesSection> createState() => _TopRecipesSectionState();
}

/// State for [TopRecipesSection].
///
/// Holds the loading future to avoid unnecessary re-fetching on rebuilds and
/// manages simple hover feedback for the section header.
class _TopRecipesSectionState extends ConsumerState<TopRecipesSection> {
  /// Tracks hover state for the section title (desktop only).
  bool _isHovering = false;

  /// Cached future for loading top recipes.
  late final Future<List<Recipe>> _recipesFuture;

  /// Maximum number of recipes displayed in this section.
  final int _limit = 3;

  /// Service used to load recipe data.
  final RecipeService _service = RecipeService();

  @override
  void initState() {
    super.initState();
    _recipesFuture = _service.getTopRecipes(limit: _limit);
  }

  @override
  Widget build(BuildContext context) {
    final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;

    final crossAxisCount = isDesktop ? 3 : 1;
    final childAspectRatio = isDesktop ? 1.03 : 1.02;
    final titleFontSize = isDesktop ? 16.0 : 20.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/recipes',
                arguments: {'preset': 'top'},
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _isHovering
                            ? AppPalette.primary
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                  child: const Text('Top-Rezepte diese Woche'),
                ),
                const SizedBox(width: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 28,
                    color: _isHovering
                        ? AppPalette.primary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FutureBuilder<List<Recipe>>(
          future: _recipesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('Fehler: ${snapshot.error}'),
              );
            }

            final recipes = snapshot.data ?? [];
            if (recipes.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Keine Rezepte gefunden.'),
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recipes.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: isDesktop ? 30.0 : 24.0,
                mainAxisSpacing: isDesktop ? 30.0 : 24.0,
                childAspectRatio: childAspectRatio,
              ),
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  titleFontSize: titleFontSize,
                  onOpen: () {
                    Navigator.pushNamed(
                      context,
                      '/recipe-detail',
                      arguments: recipe.id,
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }
}
