import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../shared/enums/category_type.dart' as my;
import '../../../models/recipe.dart';
import '../../../shared/widgets/recipe_card.dart';
import '../../recipes/services/recipe_service.dart';
import '../../../shared/widgets/sort_dropdown.dart';
import '../../../shared/paginated_sort_controller.dart';
import '../../recipes/state/recipe_filter_state.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';

/// Page displaying all recipes within a specific category.
///
/// Shows a paginated, sortable grid of recipes belonging to the selected
/// category (e.g., Breakfast, Dinner, Desserts). Features include:
/// - Header image for the category
/// - Sortable recipe grid (Newest, Popular, Alphabetical, Fastest, Difficulty, Cooking Time, Rating)
/// - Infinite scrolling pagination
/// - Responsive layout (desktop: 4 columns, mobile: 2 columns)
/// - Back navigation to categories list
class CategoryRecipesPage extends ConsumerStatefulWidget {
  final my.Category category;

  const CategoryRecipesPage({
    super.key,
    required this.category,
  });

  @override
  ConsumerState<CategoryRecipesPage> createState() =>
      _CategoryRecipesPageState();
}

class _CategoryRecipesPageState extends ConsumerState<CategoryRecipesPage> {
  final RecipeService service = RecipeService();
  late final ScrollController _scrollController;
  late final PaginatedSortController<Recipe> controller;
  double? _savedScrollOffset;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();

    controller = PaginatedSortController<Recipe>(
      pageSize: 20,
      loader: ({required int limit, required int offset, required RecipeSort sort}) {
        return service.getRecipesByCategorySorted(
          category: widget.category.name,
          limit: limit,
          offset: offset,
          sort: sort, 
        );
      },
    );


    controller.addListener(() {
      if (mounted) setState(() {});
    });

    controller.refresh();
  }

  @override
    void dispose() {
    controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    // Build responsive navigation based on screen size
    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    // Desktop layout with navigation
    if (nav.isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            nav.widget,
            Expanded(
              child: _buildContent(context, true)
            ),
          ],
        ),
      );
    }

    // Mobile layout with drawer navigation
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: _buildContent(context, false),
    );
  }

   /// Builds the main content area with category header and recipe grid.
  ///
  /// [context] Build context for theming and navigation
  /// [isDesktop] Whether to use desktop (true) or mobile (false) layout
  Widget _buildContent(BuildContext context, bool isDesktop) {
    if (controller.items.isEmpty && controller.loading){ 
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderImage(isDesktop),
              SizedBox(height: isDesktop? 20 : 8),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 100 : 20,
                  vertical: isDesktop ? 32 : 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderBlock(
                      context,
                      controller.items.length,
                      isDesktop,
                    ),

                    _buildSortingRow(isDesktop),

                    SizedBox(height: isDesktop? 24 : 10),

                    if (controller.items.isEmpty && !controller.loading)
                      const Text('Keine Rezepte in dieser Kategorie'),

                    if (controller.items.isNotEmpty)
                      _buildGrid(isDesktop),

                    const SizedBox(height: 24),

                    if (controller.loading)
                      const Center(child: CircularProgressIndicator()),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 60),
          const ResponsiveFooter(),
        ]
      )
    );
  }

  /// Builds the header image for the category.
  ///
  /// Displays a category-specific banner image from Supabase storage.
  /// Shows a fallback icon if the image fails to load.
  ///
  /// [isDesktop] Determines image height (larger on desktop)
  Widget _buildHeaderImage(bool isDesktop) {
    final double height = isDesktop ? 297 : 110;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Image.network(
        _categoryHeaderImage(widget.category),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: AppPalette.grey200,
          child: const Icon(Icons.image_not_supported, size: 50),
        ),
      ),
    );
  }

  /// Builds the header section with category name and description.
  ///
  /// Includes:
  /// - Back navigation button
  /// - Category name and recipe count
  /// - Category description
  ///
  /// [context] For theme access
  /// [recipeCount] Number of recipes in this category
  /// [isDesktop] Adjusts font sizes and spacing
  Widget _buildHeaderBlock(
    BuildContext context,
    int recipeCount,
    bool isDesktop,
  ) {
    final double fontSizeTitle = isDesktop ? 32 : 24;
    final double iconSize = isDesktop ? 32 : 24;
    final double horizontalSpacing = isDesktop ? 16 : 8;

    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.all(1),
                    child: Icon(
                      Icons.keyboard_backspace,
                      size: iconSize,
                      color: AppPalette.grey400,
                    ),
                  ),
                ),
                SizedBox(width: horizontalSpacing),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      widget.category.displayName,
                      style: TextStyle(
                        fontSize: fontSizeTitle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '($recipeCount Rezepte)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppPalette.grey400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: double.infinity),
          child: Text(
            widget.category.description,
            textAlign: TextAlign.justify,
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: isDarkTheme ? AppPalette.grey300 :
              AppPalette.grey700,
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the sorting controls row.
  ///
  /// Contains the sort dropdown that allows users to sort recipes by
  /// various criteria (newest, popularity, etc.). Preserves scroll position
  /// when changing sort order.
  ///
  /// [isDesktop]: Adjusts margin spacin
  Widget _buildSortingRow(bool isDesktop) {
    return Container(
      margin: EdgeInsets.only(
        top: 16,
        left: isDesktop ? 0 : 16,
        right: isDesktop ? 0 : 16,
      ),
      child: Row(
        children: [
          SortDropdown(
            value: controller.sort,
            isDesktop: isDesktop,
            onChanged: (v)  {
              if (v == controller.sort) return;

              () async {
                _savedScrollOffset = _scrollController.offset;
                await controller.changeSort(v);

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients && _savedScrollOffset != null) {
                    _scrollController.jumpTo(
                      _savedScrollOffset!.clamp(
                        0.0,
                        _scrollController.position.maxScrollExtent,
                        ),
                      );
                    }
                 });
              }();
            },
          )
        ],
      ),
    );
  }

  /// Builds the responsive recipe grid.
  ///
  /// Displays recipes in a grid with appropriate column count:
  /// - Desktop: 4 columns
  /// - Mobile: 2 columns
  ///
  /// Includes a "load more" button if additional recipes are available.
  ///
  /// [isDesktop]: Determines grid layout parameters
  Widget _buildGrid(bool isDesktop) {
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop ? 4 : 2,
            crossAxisSpacing: isDesktop ? 30 : 16,
            mainAxisSpacing: isDesktop ? 30 : 16,
            childAspectRatio: isDesktop ? 0.93 : 0.82,
          ),
          itemBuilder: (_, i) {
            final recipe = controller.items[i];
            return RecipeCard(
              recipe: recipe,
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
        if (!controller.loading && controller.hasMore)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Center(
              child: TextButton(
                onPressed: () {
                  controller.loadMore();
                },
                child: const Text('mehr laden'),
              ),
            ),
          ),
      ],
    );
  }

  /// Generates the Supabase storage URL for a category's header image.
  ///
  /// Images are stored in the 'category-headers' folder with filenames
  /// matching the category name.
  ///
  /// Example: 'breakfast' → 'https://.../category-headers/breakfast.png'
  ///
  /// [category]: The category to get the header image for
  /// Returns: Complete URL to the category header image
  String _categoryHeaderImage(my.Category category) {
    return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/category-headers/${category.name}.png';
  }
}