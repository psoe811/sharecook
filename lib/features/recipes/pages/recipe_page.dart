import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../models/recipe.dart';
import '../services/recipe_service.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';

import '../state/recipe_filter_state.dart';
import '../widgets/recipe_filters.dart';
import '../widgets/recipe_pagination.dart';

import '../../../shared/widgets/recipe_card.dart';
import '../../../shared/widgets/sort_dropdown.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

/// Providers used by [RecipePage] to load recipes in a paginated and filtered way.
///
/// The providers are `autoDispose` to avoid keeping stale results when the user
/// leaves the page. Filtering and sorting are performed server-side via
/// [RecipeService] to keep pagination consistent and reduce client workload.
/// 
////// Provides an instance of [RecipeService] for the recipes feature.
///
/// Kept as a Riverpod provider to make it easy to replace/mocked in tests.
final _recipeServiceProvider = Provider<RecipeService>((ref) => RecipeService());

/// Loads the current recipe "page" based on the active [RecipeFilterState].
///
/// The current page is derived from [recipeFilterProvider.page] and translated
/// to an RPC query using `limit` and `offset`.
///
/// This provider performs server-side filtering/sorting through
/// [RecipeService.getRecipesFilteredRPC].
final recipesPageProvider = FutureProvider.autoDispose<List<Recipe>>((ref) async {
  final filters = ref.watch(recipeFilterProvider);
  final service = ref.watch(_recipeServiceProvider);

  final offset = (filters.page - 1) * filters.pageSize;

  return service.getRecipesFilteredRPC(
    categories: filters.categories,
    timeBucket: filters.timeBucket,
    difficulty: filters.difficulty,
    sort: filters.sort,
    limit: filters.pageSize,
    offset: offset,
  );
});

/// Determines whether there is a next page available for the current filters.
///
/// This is useful to disable/enable pagination controls without relying on
/// client-side heuristics.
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

/// Returns the total number of recipes matching the current filters.
///
/// Used to display the hit count (e.g. "X results") above the grid
final recipesCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final filters = ref.watch(recipeFilterProvider);
  final service = ref.watch(_recipeServiceProvider);

  return service.countRecipesFiltered(
    categories: filters.categories,
    timeBucket: filters.timeBucket,
    difficulty: filters.difficulty,
  );
});

/// Scroll controller for the recipes page.
///
/// The controller is disposed automatically when the page is removed from the
/// widget tree (via `autoDispose` + `ref.onDispose`).
final recipeScrollControllerProvider =
    Provider.autoDispose<ScrollController>((ref) {
  final c = ScrollController();
  ref.onDispose(c.dispose);
  return c;
});


/// Recipe discovery page with server-side filtering, sorting and pagination.
///
/// This page acts as the main "browse/search results" screen. It displays a grid
/// of recipe cards and allows users to filter by category, time bucket and
/// difficulty as well as sort the results.
///
/// ## Features
/// - Responsive navigation (desktop navigation bar / mobile drawer)
/// - Server-side filtering and sorting via [RecipeService]
/// - Paged loading (limit/offset) controlled by [RecipeFilterState]
/// - Scroll-to-top behavior when filters/page/sort change
/// - Optional preset initialization through route arguments (e.g. "quick", "fresh", "top")
class RecipePage extends ConsumerWidget {
  const RecipePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

  
    final body = const _RecipePageBody();

    if (nav.isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            nav.widget,
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: body,
    );
  }
}

/// Stateful body for [RecipePage].
///
/// A stateful widget is used to apply route "presets" only once when the page
/// is opened (see [_appliedPreset] and [didChangeDependencies]).
class _RecipePageBody extends ConsumerStatefulWidget {
  const _RecipePageBody();

  @override
  ConsumerState<_RecipePageBody> createState() => _RecipePageBodyState();
}

class _RecipePageBodyState extends ConsumerState<_RecipePageBody> {
  /// Ensures that route presets are only applied once to avoid resetting filters
  /// on every rebuild.
  bool _appliedPreset = false;

  /// Applies optional filter presets passed via route arguments.
  ///
  /// The page can be opened with a preset (e.g. from the homepage sections).
  /// Presets are applied once after the first frame to prevent rebuild loops:
  /// - `quick`: resets filters, sets a short time bucket and fastest sort
  /// - `fresh`: resets filters and sorts by newest
  /// - `top`: resets filters and sorts by rating (descending)
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_appliedPreset) return;

    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Map) {
      final preset = args['preset'];

      // Preset nur EINMAL anwenden (sonst nervt’s bei rebuilds)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final notifier = ref.read(recipeFilterProvider.notifier);

        if (preset == 'quick') {
          notifier.resetAll();
          notifier.setTimeBucket(TimeBucket.le30);
          notifier.setSort(RecipeSort.fastest); // optional, passt aber zu "quick"
        } else if (preset == 'fresh') {
          notifier.resetAll();
          notifier.setSort(RecipeSort.newest);
        } else if (preset == 'top') {
          notifier.resetAll();
           notifier.setSort(RecipeSort.ratingDesc);
          // "Top" hat bei euch keine Sort-Option -> einfach default lassen
        }
      });
    }

    _appliedPreset = true;
  }

  /// Builds the responsive browse layout and connects UI to filter state.
  ///
  /// Desktop layout:
  /// - left sidebar: [RecipeFilters]
  /// - right side: results grid + pagination
  ///
  /// Mobile layout:
  /// - top bar with filter bottom sheet + sort dropdown
  /// - results grid + pagination below
  ///
  /// A listener scrolls back to the top whenever filters, sort order or page
  /// change to keep the UX consistent.
  @override
  Widget build(BuildContext context) {
    final scrollController = ref.watch(recipeScrollControllerProvider);
    final filters = ref.watch(recipeFilterProvider);

    // Listener: wenn Filter/Page/Sort geändert -> nach oben scrollen
    ref.listen<RecipeFilterState>(recipeFilterProvider, (prev, next) {
      if (prev == null) return;

      final changed = prev.categories != next.categories ||
          prev.timeBucket != next.timeBucket ||
          prev.difficulty != next.difficulty ||
          prev.sort != next.sort ||
          prev.page != next.page;

      if (!changed) return;
      if (!scrollController.hasClients) return;

      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });

    final asyncRecipes = ref.watch(recipesPageProvider);

    final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;

    final crossAxisCount = isDesktop ? 3 : 1;

    final content = isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              _MobileFilterBar(filters: filters),
              const SizedBox(height: 14),
              _ResultsArea(
                filters: filters,
                asyncRecipes: asyncRecipes,
                crossAxisCount: crossAxisCount,
              ),
            ],
          );

    return SingleChildScrollView(
      controller: scrollController,
      child: Column(
        children: [
          // ✅ Content bleibt zentriert + maxWidth
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 100 : 20,
                  24,
                  isDesktop ? 100 : 20,
                  24,
                ),
                child: content,
              ),
            ),
          ),

          const SizedBox(height: 64),

          // ✅ Footer volle Breite + erscheint erst beim Scrollen (am Ende)
          const ResponsiveFooter(),
        ],
      ),
    );

  }
}

/// Displays the results header, recipe grid and pagination controls.
///
/// Responsibilities:
/// - Shows a headline and the number of matching recipes ([recipesCountProvider])
/// - Renders loading skeletons while recipes are fetched
/// - Shows empty state with a "reset filters" action
/// - Displays recipe cards in a responsive grid and handles navigation to details
/// - Renders [RecipePagination] for page navigation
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
    final countAsync = ref.watch(recipesCountProvider);

    // 🔧 Feinjustierung: Titel/Treffer etwas weiter rechts
    const leftPad = 18.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // =========================
        // HEADER
        // =========================
        Padding(
          padding: const EdgeInsets.only(left: leftPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, c) {
                  final isMobile = MediaQuery.of(context).size.width < 700;

                  if (!isMobile) {
                    return Row(
                      children: [
                        Text(
                          'Rezeptewelt durchsuchen',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const Spacer(),
                        SortDropdown(
                          value: filters.sort,
                          isDesktop: true,
                          onChanged: (v) {
                            ref.read(recipeFilterProvider.notifier).setSort(v);
                          },
                        ),


                      ],
                    );
                  }

                  // ✅ Mobile: untereinander + Dropdown rechts
                  return Text(
                    'Rezeptewelt durchsuchen',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  );

                },
              ),

              const SizedBox(height: 6),

              // Treffer-Anzeige unter dem Titel
              countAsync.when(
                loading: () => Text(
                  '… Treffer',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                error: (_, _) => const SizedBox.shrink(),
                data: (count) => Text(
                  count == 1 ? '1 Treffer' : '$count Treffer',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),
        Divider(color: AppPalette.grey300),
        const SizedBox(height: 14),

        // =========================
        // CONTENT
        // =========================
        asyncRecipes.when(
          loading: () {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filters.pageSize,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 26,
                mainAxisSpacing: 26,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, index) => const _RecipeSkeletonCard(),
            );
          },
          error: (e, _) => Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Center(child: Text('Fehler: $e')),
          ),
          data: (recipes) {
            if (recipes.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        Icon(Icons.search_off,
                            size: 64, color: Colors.grey.shade500),
                        const SizedBox(height: 12),
                        const Text(
                          'Keine Rezepte gefunden',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Versuch andere Filter oder setze alles zurück.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () {
                            ref.read(recipeFilterProvider.notifier).resetAll();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Filter zurücksetzen'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final deviceType = ref.watch(deviceProvider);
            final isDesktop = deviceType == DeviceType.desktop;

            final childAspectRatio = isDesktop ? 0.91 : 1.03;
            final crossAxisSpacing = isDesktop ? 20.0 : 20.0;
            final mainAxisSpacing = isDesktop ? 20.0 : 20.0;
            
            final titleFontSize = isDesktop ? 14.0 : 18.0;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recipes.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: crossAxisSpacing,
                mainAxisSpacing: mainAxisSpacing,
                childAspectRatio: childAspectRatio,
              ),
              itemBuilder: (context, index) {
                final r = recipes[index];
                return Align(
                  alignment: Alignment.topLeft, 
                  child: RecipeCard(
                    recipe: r,
                    titleFontSize: titleFontSize,
                    onOpen: () {
                      Navigator.pushNamed(
                        context,
                        '/recipe-detail',
                        arguments: r.id,
                      );
                    },
                  ),
                );

              },
            );
          },
        ),

        const SizedBox(height: 18),

        // =========================
        // PAGINATION
        // =========================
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
                  ? () => ref
                      .read(recipeFilterProvider.notifier)
                      .setPage(filters.page - 1)
                  : null,
              onNext: canNext
                  ? () => ref
                      .read(recipeFilterProvider.notifier)
                      .setPage(filters.page + 1)
                  : null,
            );
          },
        ),
      ],
    );
  }
}

/// Placeholder card shown while recipes are loading.
///
/// Mimics the structure of a [RecipeCard] to reduce layout shifting.
class _RecipeSkeletonCard extends StatelessWidget {
  const _RecipeSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bild-Platzhalter
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Container(
              color: Colors.grey.shade300,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Sterne-Platzhalter
        Row(
          children: List.generate(
            5,
            (_) => Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Titel-Platzhalter
        Container(
          height: 14,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 14,
          width: 160,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ],
    );
  }
}


/// Compact mobile-only filter/sort bar.
///
/// - Opens a bottom sheet containing [RecipeFilters]
/// - Keeps sorting accessible via [SortDropdown]
/// - The sheet is scrollable and includes an "Apply/Show results" action
class _MobileFilterBar extends ConsumerWidget {
  final RecipeFilterState filters;

  const _MobileFilterBar({required this.filters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        // ✅ Filter Button
        OutlinedButton.icon(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              builder: (_) {
                return SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Scrollbarer Filterbereich
                        Flexible(
                          child: SingleChildScrollView(
                            child: RecipeFilters(
                              isMobile: true,
                              scrollable: false, // wir scrollen außen
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ✅ "Ergebnisse anzeigen" = einfach Sheet schließen
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Ergebnisse anzeigen'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          icon: const Icon(Icons.tune),
          label: const Text('Filter'),
        ),

        const Spacer(),

        // ✅ Sortierung rechts (wie vorher, nur jetzt auch auf Mobile sichtbar)
        Container(
          margin: const EdgeInsets.only(
            //left: 16,
            right: 24,
          ),
          child: SortDropdown(
            value: filters.sort,
            isDesktop: false,
            onChanged: (v) {
              ref.read(recipeFilterProvider.notifier).setSort(v);
            },
          ),
        ),
      ],
    );
  }
}


