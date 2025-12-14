import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../features/recipes/services/recipe_service.dart';
import '../../../data/models/recipe.dart';
import '../../../providers/auth_provider.dart'; 
import '../../recipes/pages/recipe_detail_page.dart';
import '../../../shared/constants.dart';
import '../../../shared/enums/challenge_level.dart';

class MyRecipesPage extends ConsumerStatefulWidget {
  const MyRecipesPage({super.key});

  @override
  ConsumerState<MyRecipesPage> createState() => _MyRecipesPageState();
}

class _MyRecipesPageState extends ConsumerState<MyRecipesPage> {
  final RecipeService service = RecipeService();

  // pagination state
  final int pageSize = 9;
  int offset = 0;
  bool loading = false;
  bool hasMore = true;
  List<Recipe> recipes = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitial();
    });
  }

  Future<void> _loadInitial() async {
    _refresh();
  }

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
    final nav = ResponsiveNav.build(context, ref, "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png", null);

    // auth state (to decide whether show create / list)
    final authAsync = ref.watch(authProvider);

    // determine layout: desktop or mobile
    final isDesktop = nav.isDesktop;

    Widget content;
    if (authAsync.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (authAsync.hasError || !(authAsync.asData?.value.isAuthenticated ?? false)) {
      // not authenticated -> prompt to login/register
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Bitte melde dich an, um deine Rezepte zu sehen.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              child: const Text('Login'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Registrieren'),
            ),
          ],
        ),
      );
    } else {
      // user is authenticated -> show list
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: title + divider + button
          const SizedBox(height: 20),
          const Text('Meine Rezepte', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(height: 2, color: Colors.grey.shade300),
          const SizedBox(height: 16),

          Center(
            child: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.pushNamed(context, '/recipe-form');
                if (result == true && mounted) {
                  // Update the list of recipes
                  _refresh();
                }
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

          const SizedBox(height: 20),

          if (recipes.isEmpty && !loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('Du hast noch keine Rezepte')),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = isDesktop ? 4 : 1;
                
                return Column(
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recipes.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 30,
                        mainAxisSpacing: 30,
                        childAspectRatio: 1, 
                      ),
                      itemBuilder: (context, i) {
                        final r = recipes[i];
                        return _RecipeCard(
                          recipe: r,
                          onEdit: () {
                            Navigator.pushNamed(context, '/recipe-form', arguments: r.id);
                          },
                          onDelete: () => _confirmAndDelete(r),
                          onOpen: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => RecipeDetailPage(recipeId: r.id)),
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    if (loading) const CircularProgressIndicator(),

                    if (!loading && hasMore)
                      TextButton(
                        onPressed: _loadMore,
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
        body: Container(
          color: Colors.white,
          child: Column(
            children: [
              nav.widget,
              Expanded( 
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 20),
                    child: content,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // mobile
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: content,
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  const _RecipeCard({
    required this.recipe,
    required this.onEdit,
    required this.onDelete,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final image = (recipe.imageUrls.isNotEmpty) 
        ? recipe.imageUrls.first 
        : 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/placeholder_recipe.jpg';

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: const Color(0xFFE8F4FD),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AspectRatio(
                        aspectRatio: 14 / 9,
                        child: Image.network(
                          image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.restaurant, size: 40, color: Colors.grey),
                                  SizedBox(height: 4),
                                  Text('Kein Bild', style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    // Menu button on top of the picture
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          iconSize: 20,
                          icon: const Icon(Icons.more_vert),
                          onSelected: (v) {
                            if (v == 'edit') onEdit();
                            if (v == 'delete') onDelete();
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Bearbeiten')),
                            PopupMenuItem(value: 'delete', child: Text('Löschen')),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 40, 
                child: Text(
                  recipe.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.schedule, size: 14, color: Colors.grey[700]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${recipe.cookHours}h ${recipe.cookMinutes}min',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  
                  Icon(Icons.people, size: 14, color: Colors.grey[700]),
                  const SizedBox(width: 4),
                  Text(
                    '${recipe.serves}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                  ),
                  
                  const SizedBox(width: 8),
                  
                 Image.network(
                    _getDifficultyIcon(recipe.challenge),
                    width: 30, 
                    height: 15,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getShortDifficulty(recipe.challenge),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDifficultyIcon(ChallengeLevel difficulty) {
    switch (difficulty) {
      case ChallengeLevel.easy:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_1.png";
      case ChallengeLevel.medium:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_2.png";
      case ChallengeLevel.hard:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_3.png";
    
    }
  }

  String _getShortDifficulty(ChallengeLevel difficulty) {
    switch (difficulty) {
      case ChallengeLevel.easy:
        return 'Einfach';
      case ChallengeLevel.medium:
        return 'Mittel';
      case ChallengeLevel.hard:
        return 'Schwer';
     
    }
  }
}