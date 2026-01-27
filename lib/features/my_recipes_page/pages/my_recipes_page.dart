import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../features/recipes/services/recipe_service.dart';
import '../../../models/recipe.dart';
import '../../../providers/auth_provider.dart'; 
import '../../recipes/pages/recipe_detail_page.dart';
import '../../../shared/widgets/recipe_card.dart';
import '../../auth/widgets/auth_required.dart';
import '../../auth/widgets/auth_page_wrapper.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';

/// Page displaying the authenticated user's created recipes.
///
/// Shows a paginated grid of recipes created by the current user with
/// options to create new recipes, edit existing ones, or delete recipes.
/// Requires authentication - non-authenticated users see a login prompt.
///
/// ## Features
/// - Responsive grid layout (4 columns on desktop, 2 on mobile)
/// - Infinite scrolling pagination
/// - Create, edit, and delete functionality
/// - Authentication-required content
/// - Automatic refresh on authentication state changes
class MyRecipesPage extends ConsumerStatefulWidget {
  const MyRecipesPage({super.key});

  @override
  ConsumerState<MyRecipesPage> createState() => _MyRecipesPageState();
}

class _MyRecipesPageState extends ConsumerState<MyRecipesPage> {
  final RecipeService service = RecipeService();

   bool _wasAuthenticated = false;
   bool _didInitialLoad = false;

  // Pagination state
  final int pageSize = 20;
  int offset = 0;
  bool loading = false;
  bool hasMore = true;
  List<Recipe> recipes = [];

  /// Refreshes the recipe list from the beginning.
  ///
  /// Resets pagination state and loads the first page of user's recipes.
  /// Called on initial load, authentication changes, or manual refreshes.
  Future<void> _refresh() async {
    if (mounted) {
      setState(() {
        loading = true;
        offset = 0;
        hasMore = true;
        recipes = [];
      });
    }

    final auth = ref.read(authProvider);
    final userId = auth.asData?.value.userId;
    if (userId == null) {
      if (mounted) {
        setState(() => loading = false);
      }
      return;
    }

    try {
      final fetched = await service.getRecipesByUser(
        userId: userId,
        limit: pageSize,
        offset: 0,
      );
      if (mounted) {
        setState(() {
          recipes = fetched;
          offset = fetched.length;
          hasMore = fetched.length == pageSize;
        });
      }
    } catch (e) {
      debugPrint('Failed load user recipes: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  /// Loads the next page of recipes for infinite scrolling.
  ///
  /// Appends new recipes to the existing list. Only loads if there are
  /// more recipes available and not already loading.
  Future<void> _loadMore() async {
    if (loading || !hasMore) return;
    if (mounted) {
      setState(() => loading = true);
    }

    final auth = ref.read(authProvider);
    final userId = auth.asData?.value.userId;
    if (userId == null) {
      if (mounted) {
        setState(() => loading = false);
      }
      return;
    }

    try {
      final fetched = await service.getRecipesByUser(
        userId: userId,
        limit: pageSize,
        offset: offset,
      );

      if (mounted) {
        setState(() {
          recipes.addAll(fetched);
          offset += fetched.length;
          hasMore = fetched.length == pageSize;
        });
      }
    } catch (e) {
      debugPrint('Failed load more user recipes: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  /// Shows confirmation dialog and deletes a recipe if confirmed.
  ///
  /// [r] The recipe to delete
  Future<void> _confirmAndDelete(Recipe r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text('Möchtest du das Rezept "${r.name}" wirklich löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Löschen')),
        ],
      ),
    );

    if (ok == true) {
      try {
        await service.deleteRecipe(r.id);
        if (!mounted) return;
        setState(() {
          recipes.removeWhere((x) => x.id == r.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rezept gelöscht')));
      } catch (e) {
        debugPrint('Delete error: $e');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fehler beim Löschen')));
      }
    }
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
      null);

    // auth state (to decide whether show create / list)
    final authAsync = ref.watch(authProvider);

    // Listen to auth changes to refresh when user logs in
    ref.listen(authProvider, (previous, next) {
      final wasAuth = _wasAuthenticated;
      final isAuth = next.value?.isAuthenticated ?? false;

      if (!wasAuth && isAuth) {
        _refresh();
      }

      _wasAuthenticated = isAuth;
    });

    // Initial load when authenticated
    if (!_didInitialLoad && authAsync.value?.isAuthenticated == true) {
      _didInitialLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refresh();
      });
    }

    // determine layout: desktop or mobile
    final isDesktop = nav.isDesktop;

    Widget content;
    if (authAsync.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (authAsync.hasError || !(authAsync.asData?.value.isAuthenticated ?? false)) {
      // not authenticated -> prompt to login/register
      content = const AuthRequired(
        message: 'Bitte melde dich an, um deine Rezepte zu sehen.',
      );
      
    } else {
      // user is authenticated -> show recipe list
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: title + button
          PageHeader(title: 'Meine Rezepte'),
          const SizedBox(height: 16),

          Center(
            child: ElevatedButton(
              onPressed: ()  {
                () async {
                  final result = await Navigator.pushNamed(context, '/recipe-form');
                  if (result == true && mounted) {
                    // Update the list of recipes
                    _refresh();
                  }
                }();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPalette.primary,
                foregroundColor: AppPalette.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                'Rezept erstellen',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),

          const SizedBox(height: 30),

          if (recipes.isEmpty && !loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('Du hast noch keine Rezepte')),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = isDesktop ? 4 : 2;
                final childAspectRatio = isDesktop ? 0.93 : 0.82;
                
                return Column(
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recipes.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: isDesktop ? 30 : 16,
                        mainAxisSpacing: isDesktop ? 30 : 16,
                        childAspectRatio: childAspectRatio, 
                      ),
                      itemBuilder: (context, i) {
                        final r = recipes[i];
                        return RecipeCard(
                            recipe: r,
                            onOpen: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecipeDetailPage(recipeId: r.id),
                                ),
                              );
                            },
                            onEdit: () {
                              Navigator.pushNamed(
                                context,
                                '/recipe-form',
                                arguments: r.id,
                              );
                            },
                            onDelete: () {
                              _confirmAndDelete(r);
                            },
                          );
                      },
                    ),

                    const SizedBox(height: 12),

                    if (loading) const CircularProgressIndicator(),

                    if (!loading && hasMore)
                      OutlinedButton(
                        onPressed: () {
                          _loadMore();
                        },
                        child: const Text('mehr laden'),
                      ),
                  ],
                );
              },
            )
        ],
      );
    }

    // Desktop layout
    if (isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            nav.widget,
            Expanded(
              child: authAsync.value?.isAuthenticated == true
                  ? SingleChildScrollView(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 100,
                              right: 100,
                              bottom: 100,
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1920),
                              child: content,
                            ),
                          ),
                          const ResponsiveFooter(),
                        ]  
                      ),
                    )
                  : AuthPageWrapper(
                      child: content, 
                    ),
            ),
          ],
        ),
      );
    }

    // mobile layout
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: content is AuthRequired
        ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30), 
          child: AuthPageWrapper(child: content),
        )
        : SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 100 : 20,
                    vertical: isDesktop ? 32 : 16,
                  ),
                  child: content,
              ),
              const SizedBox(height: 60),
              const ResponsiveFooter(),
            ],
          ),

        ),
    );
  }
}
