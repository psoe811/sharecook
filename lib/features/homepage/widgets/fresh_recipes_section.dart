import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../models/recipe.dart';
import '../../recipes/services/recipe_service.dart';
import '../../../shared/widgets/recipe_card.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

/// Homepage section displaying the most recent ("fresh") recipes with load-more pagination.
///
/// Unlike the other homepage sections, this widget keeps an internal list of
/// already loaded recipes and supports incremental loading using `limit/offset`.
///
/// ## Features
/// - Initial load on first render
/// - "Load more" button for pagination
/// - Responsive grid layout (desktop vs. mobile)
/// - Hover feedback on the section title (desktop)
/// - Navigation to the full recipe list with `preset: 'fresh'`
class FreshRecipesSection extends ConsumerStatefulWidget {
  /// Creates the "Fresh Recipes" homepage section.
  const FreshRecipesSection({super.key});

  @override
  ConsumerState<FreshRecipesSection> createState() => _FreshRecipesSectionState();
}

/// State for [FreshRecipesSection].
///
/// Stores paging state (offset, loading flag, hasMore) and accumulates
/// results in a list to support "load more" behavior.
class _FreshRecipesSectionState extends ConsumerState<FreshRecipesSection> {
  /// Page size for each fetch request.
  final int _pageSize = 20;

  /// Current offset used for limit/offset pagination.
  int _offset = 0;

  /// Whether a fetch request is currently in flight.
  bool _isLoading = false;

  /// Whether more recipes may exist on the backend.
  bool _hasMore = true;

  /// Accumulated list of loaded recipes displayed in the grid.
  final List<Recipe> _recipes = [];

  /// Service used to load recipe data.
  final RecipeService _service = RecipeService();

  /// Tracks hover state for the section title (desktop only).
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  /// Loads the next batch of fresh recipes and appends them to the list.
  ///
  /// Uses a guard to prevent parallel requests and stops when [_hasMore] is false.
  /// After loading:
  /// - [_offset] is increased by the number of received items
  /// - [_hasMore] is updated based on whether a full page was returned
  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    final newRecipes = await _service.getFreshRecipes(
      limit: _pageSize,
      offset: _offset,
    );

    setState(() {
      _recipes.addAll(newRecipes);
      _offset += newRecipes.length;
      _isLoading = false;
      _hasMore = newRecipes.length == _pageSize;
    });
  }

  @override
  Widget build(BuildContext context) {
    final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;

    final crossAxisCount = isDesktop ? 4 : 2;
    final childAspectRatio = isDesktop ? 0.93 : 0.81;
    final titleFontSize = isDesktop ? 16.0 : 14.0;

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
                arguments: {'preset': 'fresh'},
              );
            },
            child: Container(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Frische Rezepte',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: _isHovering
                              ? AppPalette.primary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.arrow_forward,
                    size: 28,
                    color: _isHovering
                        ? AppPalette.primary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ],
              ),
            ),
          ),
        ),

        if (_recipes.isEmpty && _isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),

        if (_recipes.isEmpty && !_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Keine Rezepte gefunden.'),
          ),

        if (_recipes.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recipes.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: isDesktop ? 30.0 : 24.0,
              mainAxisSpacing: isDesktop ? 30.0 : 24.0,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: (context, index) {
              final recipe = _recipes[index];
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
          ),

        const SizedBox(height: 24),

        if (_hasMore)
          Center(
            child: OutlinedButton(
              onPressed: _isLoading ? null : _loadMore,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Mehr laden'),
            ),
          ),
      ],
    );
  }
}
