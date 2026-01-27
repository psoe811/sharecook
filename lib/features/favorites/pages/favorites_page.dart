import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import 'package:sharecook/shared/constants.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../shared/widgets/recipe_card.dart';

import '../services/favorites_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/recipe.dart';
import '../../auth/widgets/auth_required.dart';
import '../../auth/widgets/auth_page_wrapper.dart';
import '../../../shared/widgets/sort_dropdown.dart';
import '../../../shared/paginated_sort_controller.dart';
import '../../recipes/state/recipe_filter_state.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';

/// Page for managing user's favorite recipes.
///
/// Allows authenticated users to:
/// - View their saved recipes in a paginated grid
/// - Sort recipes by various criteria (newest, popularity, etc.)
/// - Select multiple recipes for batch operations
/// - Remove individual or multiple recipes from favorites
/// - Navigate to recipe details
class FavoritesPage extends ConsumerStatefulWidget {
  const FavoritesPage({super.key});

  @override
  ConsumerState<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends ConsumerState<FavoritesPage> {
  final FavoritesService service = FavoritesService();

  bool _wasAuthenticated = false;
  bool _didInitialLoad = false;

  late PaginatedSortController<Recipe> controller;

  bool selectionMode = false;
  final Set<String> selectedIds = {};

  @override
  void initState() {
    super.initState();

    controller = PaginatedSortController<Recipe>(
      pageSize: 20,
      loader: ({required limit, required offset, required RecipeSort sort}) {
        final userId = ref.read(authProvider).value?.userId;
        if (userId == null) return Future.value([]);

        return service.getFavorites(
          userId: userId,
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
    super.dispose();
  }

  /// Toggles selection state for a single recipe.
  ///
  /// Adds or removes the recipe ID from [selectedIds] based on current state.
  ///
  /// [recipeId]: The ID of the recipe to toggle selection for.
  void _toggleSelection(String recipeId) {
    setState(() {
      if (selectedIds.contains(recipeId)) {
        selectedIds.remove(recipeId);
      } else {
        selectedIds.add(recipeId);
      }
    });
  }

  /// Toggles selection for all currently loaded recipes.
  ///
  /// If all recipes are selected, clears the selection.
  /// Otherwise, selects all currently loaded recipes.
  void _toggleSelectAll() {
    setState(() {
      final allIds = controller.items.map((r) => r.id).toSet();

      if (selectedIds.length == allIds.length) {
        selectedIds.clear();
      } else {
        selectedIds
          ..clear()
          ..addAll(allIds);
        selectionMode = true;
      }
    });
  }

  /// Shows confirmation dialog and removes a single recipe from favorites.
  ///
  /// Displays an alert dialog asking for confirmation, then removes the recipe
  /// from the user's favorites. Updates the UI and shows a snackbar notification.
  ///
  /// [recipe]: The recipe to remove from favorites.
  Future<void> _confirmRemoveSingle(Recipe recipe) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Aus Merkliste entfernen'),
        content: Text(
          'Möchtest du "${recipe.name}" aus deiner Merkliste entfernen?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Entfernen'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final userId = ref.read(authProvider).value?.userId;
    if (userId == null) return;

    try {
      await service.removeFromFavorites(userId, recipe.id);

      if (!mounted) return;
      setState(() {
        controller.items.removeWhere((r) => r.id == recipe.id);
        selectedIds.remove(recipe.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rezept aus Merkliste entfernt')),
      );
    } catch (e) {
      debugPrint('Single remove error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fehler beim Entfernen')),
      );
    }
  }

  /// Shows confirmation dialog and removes all selected recipes from favorites.
  ///
  /// Displays an alert dialog for batch removal confirmation, then removes
  /// all selected recipes from the user's favorites. Updates the UI and shows
  /// a snackbar notification.
  Future<void> _confirmRemoveSelected() async {
    if (selectedIds.isEmpty) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Aus Merkliste entfernen'),
        content: const Text(
          'Möchtest du die ausgewählten Rezepte aus deiner Merkliste entfernen?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Entfernen'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final userIdNullable = ref.read(authProvider).value?.userId;
    if (userIdNullable == null) return;
    final userId = userIdNullable; 

    final idsToRemove = selectedIds.where((id) => id.isNotEmpty).toList();

    for (final recipeId in idsToRemove) {
      try {
        await service.removeFromFavorites(userId, recipeId);
      } catch (e) {
        debugPrint('Fehler beim Entfernen von $recipeId: $e');

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fehler beim Entfernen eines Rezepts'),
          ),
        );
      }
    }

    // Updating UI after deletion
    setState(() {
      controller.items.removeWhere(
        (r) => selectedIds.contains(r.id),
      );
      selectedIds.clear();
      selectionMode = false;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ausgewählte Rezepte entfernt'),
      backgroundColor: AppPalette.success,),
    );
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

    final authAsync = ref.watch(authProvider);
    ref.listen(authProvider, (previous, next) {
      final isAuth = next.value?.isAuthenticated ?? false;

      if (!_wasAuthenticated && isAuth) {
        controller.refresh();
      }

      _wasAuthenticated = isAuth;
    });

    if (!_didInitialLoad && authAsync.value?.isAuthenticated == true) {
      _didInitialLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.refresh();
      });
    }

    Widget content;

    if (authAsync.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (!authAsync.value!.isAuthenticated) {
      // not authenticated 
      content = const AuthRequired(
        message: 'Bitte melde dich an, um deine Merkliste zu sehen.',
      );
    } else {
      // authenticated 
      content = _buildFavoritesContent(nav.isDesktop);
    }
    // Desktop
    if (nav.isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            nav.widget,
            Expanded(child: content),
          ],
        ),
      );
    }
    // Mobile
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: content is AuthRequired
        ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30), 
          child: AuthPageWrapper(child: content),
        )
        : SingleChildScrollView(
            child: content,
          ),
    );
  }

  /// Builds the main content area for authenticated users.
  ///
  /// [isDesktop]: Whether to use desktop (true) or mobile (false) layout.
  /// Returns: Widget containing header, actions, and recipe grid.
  Widget _buildFavoritesContent(bool isDesktop) {
    final padding = isDesktop 
      ? const EdgeInsets.symmetric(horizontal: 100, vertical: 30)
      : const EdgeInsets.symmetric(horizontal: 20, vertical: 10);
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(isDesktop),
                const SizedBox(height: 12),
                Container(
                height: 2,
                color: AppPalette.grey300,
              ),
                const SizedBox(height: 12),
                _buildActionsRow(),
                const SizedBox(height: 24),
                _buildGrid(isDesktop),
              ],
            ),
          ),
          const SizedBox(height: 60),
          const ResponsiveFooter(),
        ],
      ),
    );
  }

  /// Builds the page header with title and sort controls.
  ///
  /// [isDesktop]: Adjusts sort dropdown styling for desktop/mobile.
  /// Returns: Row containing favorites icon, title, and sort dropdown.
  Widget _buildHeader(bool isDesktop) {
    return Row(
      children: [
        Image.network(
          "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/icon_favorite.png",
          width: 32,
        ),
        const SizedBox(width: 8),
        const Text(
          'Merkliste',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        SortDropdown(
          value: controller.sort,
          isDesktop: isDesktop,
          onChanged: (newValue) {
            controller.changeSort(newValue); 
          },
        ),
      ],
    );
  }

  /// Builds the actions row below the header.
  ///
  /// Shows:
  /// - Recipe count
  /// - Selection mode toggle button
  /// - Select all/none button
  /// - Delete selected button (when in selection mode)
  ///
  /// Returns: Row with action buttons.
  Widget _buildActionsRow() {
    return Row(
      children: [
        Text('${controller.items.length} Rezepte'),
        const SizedBox(width: 8),

        TextButton.icon(
          onPressed: () => setState(() => selectionMode = !selectionMode),
          icon: const Icon(Icons.check_box_outlined, color: AppPalette.primary),
          label: const Text('Auswählen', style: TextStyle(color: AppPalette.primary)),
          style: TextButton.styleFrom(
          foregroundColor: AppPalette.grey400, 
  ),
        ),

        TextButton(
          onPressed: controller.items.isEmpty ? null : _toggleSelectAll,
           style: TextButton.styleFrom(
            foregroundColor: AppPalette.black,
          ),
          child: Text(
            selectedIds.length == controller.items.length ? 'Keine' : 'Alle',
            style: const TextStyle(color: AppPalette.primary),
          ),
        ),

        const Spacer(),

        if (selectionMode && selectedIds.isNotEmpty)
          TextButton.icon(
            onPressed: () {
              _confirmRemoveSelected();
            },
            icon: const Icon(Icons.delete, color: primaryOrange),
            label: const Text('Löschen', style: TextStyle(color: primaryOrange)),
          ),
      ],
    );
  }

  /// Builds the responsive grid of favorite recipes.
  ///
  /// Displays recipes in a grid with appropriate sizing for desktop/mobile.
  /// Shows loading indicator or "load more" button as needed.
  ///
  /// [isDesktop]: Determines grid layout parameters.
  /// Returns: Column containing recipe grid and pagination controls.
  Widget _buildGrid(bool isDesktop) {
    if (controller.items.isEmpty && !controller.loading) {
      return const Center(child: Text('Deine Merkliste ist leer'));
    }

    final childAspectRatio = isDesktop ? 0.93 : 0.83;
    final crossAxisSpacing = isDesktop ? 30.0 : 15.0;
    final mainAxisSpacing = isDesktop ? 30.0 : 15.0;
    final titleFontSize = isDesktop ? 14.0 : 13.0;

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop ? 4 : 2,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: mainAxisSpacing,
            childAspectRatio: childAspectRatio,
          ),
          
          itemBuilder: (_, i) {
            final r = controller.items[i];
            return RecipeCard(
              recipe: r,
              onOpen: () {
                Navigator.pushNamed(
                  context,
                  '/recipe-detail',
                  arguments: r.id,
                );
              },
              titleFontSize: titleFontSize,
              onDelete: () {
                _confirmRemoveSingle(r);
              },
              selectable: selectionMode,
              selected: selectedIds.contains(r.id),
              onSelectToggle: () => _toggleSelection(r.id),
            );
          },
        ),

        const SizedBox(height: 16),

        if (controller.loading) const CircularProgressIndicator(),

        if (!controller.loading && controller.hasMore)
          TextButton(
            onPressed: () {
              controller.loadMore();
            },
            child: const Text('mehr laden'),
          ),
      ],
    );
  }
}
