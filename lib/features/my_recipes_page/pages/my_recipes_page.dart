import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../features/recipes/services/recipe_service.dart';
import '../../../models/recipe.dart';
import '../../../providers/auth_provider.dart'; 
import '../../recipes/pages/recipe_detail_page.dart';
import '../../../shared/constants.dart';
import '../../../shared/widgets/recipe_card.dart';
import '../../auth/widgets/auth_required.dart';
import '../../auth/widgets/auth_page_wrapper.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';


class MyRecipesPage extends ConsumerStatefulWidget {
  const MyRecipesPage({super.key});

  @override
  ConsumerState<MyRecipesPage> createState() => _MyRecipesPageState();
}

class _MyRecipesPageState extends ConsumerState<MyRecipesPage> {
  final RecipeService service = RecipeService();

   bool _wasAuthenticated = false;
   bool _didInitialLoad = false;

  // pagination state
  final int pageSize = 20;
  int offset = 0;
  bool loading = false;
  bool hasMore = true;
  List<Recipe> recipes = [];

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
    final nav = ResponsiveNav.build(
      context, 
      ref, 
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null);

    // auth state (to decide whether show create / list)
    final authAsync = ref.watch(authProvider);

    ref.listen(authProvider, (previous, next) {
      final wasAuth = _wasAuthenticated;
      final isAuth = next.value?.isAuthenticated ?? false;

      if (!wasAuth && isAuth) {
        _refresh();
      }

      _wasAuthenticated = isAuth;
    });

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
      // user is authenticated -> show list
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
                backgroundColor: primaryOrange,
                foregroundColor: white,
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

    // scaffold with responsive nav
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

    // mobile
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
