import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/recipe.dart';
import '../services/recipe_service.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';

import '../state/recipe_filter_state.dart';
import '../widgets/recipe_filters.dart';
import '../widgets/recipe_pagination.dart';

// Fürs Grid: nimm erstmal die "schöne" Homepage Card.
// Wenn du später wechseln willst, sagst du einfach Bescheid.
import '../../homepage/widgets/recipe_card.dart' as home;

final _recipeServiceProvider = Provider<RecipeService>((ref) => RecipeService());

// lädt eine "Seite" anhand Filterstate (server-side)
final recipesPageProvider = FutureProvider.autoDispose<List<Recipe>>((ref) async {
  final filters = ref.watch(recipeFilterProvider);
  final service = ref.watch(_recipeServiceProvider);

  final offset = (filters.page - 1) * filters.pageSize;

  return service.getRecipesFiltered(
    categories: filters.categories,
    timeBucket: filters.timeBucket,
    difficulty: filters.difficulty,
    sort: filters.sort,
    limit: filters.pageSize,
    offset: offset,
  );
});

class RecipePage extends ConsumerWidget {
  const RecipePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final body = const _RecipePageBody();

    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: body,
    );
  }
}

class _RecipePageBody extends ConsumerWidget {
  const _RecipePageBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(recipeFilterProvider);
    final asyncRecipes = ref.watch(recipesPageProvider);

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    final crossAxisCount = width >= 1400 ? 4 : width >= 1100 ? 3 : width >= 700 ? 2 : 1;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1800), // du hast 1800 ja schon genutzt
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sidebar
                    const SizedBox(
                      width: 320,
                      child: RecipeFilters(),
                    ),
                    const SizedBox(width: 28),

                    // Results
                    Expanded(
                      child: _ResultsArea(
                        filters: filters,
                        asyncRecipes: asyncRecipes,
                        crossAxisCount: crossAxisCount,
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    // Mobile: Filter oben als Panel (kann man später auch als BottomSheet machen)
                    const RecipeFilters(isMobile: true),
                    const SizedBox(height: 16),

                    Expanded(
                      child: _ResultsArea(
                        filters: filters,
                        asyncRecipes: asyncRecipes,
                        crossAxisCount: crossAxisCount,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ResultsArea extends ConsumerWidget {
  final RecipeFilterState filters;
  final AsyncValue<List<Recipe>> asyncRecipes;
  final int crossAxisCount;

  const _ResultsArea({
    required this.filters,
    required this.asyncRecipes,
    required this.crossAxisCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          children: [
            Text(
              'Rezepte',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const Spacer(),

            // Sort Dropdown
            DropdownButton<RecipeSort>(
              value: filters.sort,
              onChanged: (v) {
                if (v == null) return;
                ref.read(recipeFilterProvider.notifier).setSort(v);
              },
              items: const [
                DropdownMenuItem(
                  value: RecipeSort.newest,
                  child: Text('Neueste'),
                ),
                DropdownMenuItem(
                  value: RecipeSort.fastest,
                  child: Text('Schnellste'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(color: Colors.grey.shade300),
        const SizedBox(height: 14),

        Expanded(
          child: asyncRecipes.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Fehler: $e')),
            data: (recipes) {
              if (recipes.isEmpty) {
                return const Center(
                  child: Text('Keine Rezepte für diese Filter gefunden.'),
                );
              }

              return GridView.builder(
                itemCount: recipes.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 22,
                  mainAxisSpacing: 22,
                  mainAxisExtent: 280,
                ),
                itemBuilder: (context, index) {
                  final r = recipes[index];
                  return home.RecipeCard(
                    recipe: r,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/recipe-detail',
                        arguments: r.id,
                      );
                    },
                  );
                },
              );
            },
          ),
        ),

        const SizedBox(height: 14),

        // Pagination: erstmal simple (prev/next + aktuelle Seite)
        RecipePagination(
          page: filters.page,
          onPrev: () => ref.read(recipeFilterProvider.notifier).setPage(filters.page - 1),
          onNext: () => ref.read(recipeFilterProvider.notifier).setPage(filters.page + 1),
        ),
      ],
    );
  }
}
