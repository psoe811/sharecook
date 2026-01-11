import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/recipe.dart';
import '../services/recipe_service.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';

import '../state/recipe_filter_state.dart';
import '../widgets/recipe_filters.dart';
import '../widgets/recipe_pagination.dart';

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

final hasNextProvider = FutureProvider.autoDispose<bool>((ref) async {
  final filters = ref.watch(recipeFilterProvider);
  final service = ref.watch(_recipeServiceProvider);

  final offset = (filters.page - 1) * filters.pageSize;

  return service.hasNextRecipesFiltered(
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

    final crossAxisCount =
        width >= 1400 ? 4 : width >= 1100 ? 3 : width >= 700 ? 2 : 1;

    // ✅ ONE PAGE SCROLL: alles wird von diesem ScrollView bewegt
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1800),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Desktop: Filter ohne eigene Scrollbar
                    SizedBox(
                      width: 320,
                      child: RecipeFilters(scrollable: false),
                    ),
                    const SizedBox(width: 28),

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mobile: Filter darf scrollen (sonst wird’s extrem lang)
                    const RecipeFilters(isMobile: true, scrollable: true),
                    const SizedBox(height: 16),

                    _ResultsArea(
                      filters: filters,
                      asyncRecipes: asyncRecipes,
                      crossAxisCount: crossAxisCount,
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
              'Rezeptewelt durchsuchen',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const Spacer(),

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

        // ✅ KEIN Expanded mehr -> Grid wächst mit und Page scrollt
        asyncRecipes.when(
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Center(child: Text('Fehler: $e')),
          ),
          data: (recipes) {
            if (recipes.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: Text('Keine Rezepte für diese Filter gefunden.')),
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recipes.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 22,
                mainAxisSpacing: 22,
                childAspectRatio: 0.85, // stabiler als 0.9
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

        const SizedBox(height: 14),

        Builder(
          builder: (context) {
            final pageSize = filters.pageSize;
            final recipes = asyncRecipes.maybeWhen(
              data: (r) => r,
              orElse: () => const <Recipe>[],
            );


            final canPrev = filters.page > 1;
            final canNext = recipes.length == pageSize;

            return RecipePagination(
              page: filters.page,
              canNext: canNext,
              onPrev: canPrev
                  ? () => ref.read(recipeFilterProvider.notifier).setPage(filters.page - 1)
                  : null,
              onNext: canNext
                  ? () => ref.read(recipeFilterProvider.notifier).setPage(filters.page + 1)
                  : null,
            );
          },
        ),

      ],
    );
  }
}
