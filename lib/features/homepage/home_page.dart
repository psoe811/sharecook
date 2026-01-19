import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/features/homepage/widgets/recipe_carousel_section.dart';

import 'package:sharecook/models/recipe.dart';
import 'package:sharecook/features/recipes/services/recipe_service.dart';
import 'package:sharecook/features/homepage/widgets/recipe_card.dart';
import 'package:sharecook/shared/widgets/app_navigation/responsive_nav.dart';
import 'package:sharecook/shared/widgets/app_navigation/mobile_drawer.dart';
import 'package:sharecook/shared/enums/category_type.dart' as my;
import 'package:sharecook/features/categories/pages/category_recipes_page.dart';
import 'package:sharecook/features/categories/pages/categories_page.dart';
import 'dart:math' as math;
import '../../../shared/widgets/footer/responsive_footer.dart';
import 'package:sharecook/features/recipes/pages/recipe_detail_page.dart';


class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    // Desktop-Version
    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // Navigationsleiste oben
            nav.widget,

            // Haupt-Content
            const Expanded(
              child: _HomePageContent(),
            ),
          ],
        ),
      );
    }

    // Mobile / Tablet-Version
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      backgroundColor: Colors.white,
      body: const _HomePageContent(),
    );
  }
}

class _HomePageContent extends StatelessWidget {
  const _HomePageContent();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    const maxContentWidth = 1320.0;
    final horizontal = w >= 1320 ? 32.0 : w >= 700 ? 24.0 : 16.0;
    final isDesktop = w >= 900;

    return SingleChildScrollView(
      child: Column(
        children: [
          // =========================
          // 🔹 CONTENT (zentriert)
          // =========================
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ✅ HERO
                    FutureBuilder<List<Recipe>>(
                      future: RecipeService().getRecipes(limit: 3),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'Fehler beim Laden: ${snapshot.error}',
                            ),
                          );
                        }

                        final recipes = snapshot.data ?? [];
                        if (recipes.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        return _HeroSection(recipes: recipes);
                      },
                    ),

                    const SizedBox(height: 72),

                    // ✅ TOP-REZEPTE
                    Text(
                      'Top-Rezepte diese Woche',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _TopRecipesSection(isDesktop: isDesktop),

                    const SizedBox(height: 32),

                    // ✅ QUICK & EASY
                    Text(
                      'Schnell & einfach (≤ 30min)',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 16),
                    const _QuickAndEasyGrid(),

                    const SizedBox(height: 32),

                    // ✅ KATEGORIEN
                    Text(
                      'Beliebte Kategorien',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 16),
                    const _PopularCategoriesSection(),

                    const SizedBox(height: 80),

                    // ✅ NEUESTE REZEPTE
                    Text(
                      'Neueste Rezepte',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 16),
                    const _FreshRecipesSection(),
                  ],
                ),
              ),
            ),
          ),

          // =========================
          // 🔹 FOOTER (volle Breite)
          // =========================
          const SizedBox(height: 48),
          ResponsiveFooter(),
        ],
      ),
    );
  }
}

/// Top: rating desc + Carousel
class _TopRecipesSection extends StatefulWidget {
  final bool isDesktop;
  const _TopRecipesSection({required this.isDesktop});

  @override
  State<_TopRecipesSection> createState() => _TopRecipesSectionState();
}

class _TopRecipesSectionState extends State<_TopRecipesSection> {
  late Future<List<Recipe>> _future;

  @override
  void initState() {
    super.initState();
    _future = RecipeService().getTopRatedRecipes(limit: 10);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Recipe>>(
      future: _future,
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
            child: Text('Fehler beim Laden: ${snapshot.error}'),
          );
        }

        final recipes = snapshot.data ?? [];
        if (recipes.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Keine Rezepte gefunden.'),
          );
        }

        // Desktop: größere Cards + Pfeile
        // Mobile/Tablet: kleinere Cards + keine Pfeile, eher swipen
        final itemWidth = widget.isDesktop ? 320.0 : 260.0;
        final height = widget.isDesktop ? 360.0 : 300.0;

        return RecipeCarousel(
          recipes: recipes,
          itemWidth: itemWidth,
          height: height,
          gap: widget.isDesktop ? 24 : 16,
          showArrows: widget.isDesktop,
          listPadding: EdgeInsets.zero, // Padding kommt vom Content-Container
        );
      },
    );
  }
}

/// Grid für Schnell & einfach
class _QuickAndEasyGrid extends StatelessWidget {
  const _QuickAndEasyGrid();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1100
        ? 4
        : width >= 800
            ? 3
            : 2;

    return FutureBuilder<List<Recipe>>(
      future: RecipeService().getQuickAndEasyRecipes(limit: 4),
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
            child: Text('Fehler beim Laden: ${snapshot.error}'),
          );
        }

        final recipes = snapshot.data ?? [];
        if (recipes.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Keine Rezepte gefunden.'),
          );
        }

        const cardHeight = 360.0;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.95, // <-- feinjustierbar
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),

          itemBuilder: (context, index) {
            final recipe = recipes[index];
            return RecipeCard(
              recipe: recipe,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecipeDetailPage(recipeId: recipe.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _FreshRecipesSection extends StatefulWidget {
  const _FreshRecipesSection();

  @override
  State<_FreshRecipesSection> createState() => _FreshRecipesSectionState();
}

class _FreshRecipesSectionState extends State<_FreshRecipesSection> {
  static const int _initialLoad = 20;
  static const int _pageSize = 12;

  final List<Recipe> _recipes = [];
  bool _loading = false;
  bool _hasMore = true;
  String? _error;

  final GlobalKey _bottomButtonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
      _recipes.clear();
      _hasMore = true;
    });

    try {
      final first = await RecipeService().getAllRecipes(limit: _initialLoad, offset: 0);
      setState(() {
        _recipes.addAll(first);
        _hasMore = first.length == _initialLoad; // wenn weniger zurückkommt: nix mehr da
      });
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final next = await RecipeService().getAllRecipes(
        limit: _pageSize,
        offset: _recipes.length, // ✅ wichtig: offset = bereits geladene
      );

      setState(() {
        _recipes.addAll(next);
        _hasMore = next.length == _pageSize;
      });

      // optional smooth scroll zum Button
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final ctx = _bottomButtonKey.currentContext;
        if (ctx == null) return;
        await Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          alignment: 0.15,
        );
      });
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1100
        ? 4
        : width >= 800
            ? 3
            : 2;

    const cardHeight = 360.0;

    if (_loading && _recipes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null && _recipes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text('Fehler beim Laden: $_error'),
      );
    }

    if (_recipes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('Keine Rezepte gefunden.'),
      );
    }

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _recipes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisExtent: cardHeight,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final recipe = _recipes[index];
            return RecipeCard(
              recipe: recipe,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecipeDetailPage(recipeId: recipe.id),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 20),

        Align(
          key: _bottomButtonKey,
          alignment: Alignment.center,
          child: _hasMore
              ? OutlinedButton(
                  onPressed: _loading ? null : _loadMore,
                  child: Text(_loading ? 'Lade…' : 'Mehr anzeigen (+12)'),
                )
              : const Text('Keine weiteren Rezepte.'),
        ),

        if (_error != null && _recipes.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Fehler: $_error', style: const TextStyle(color: Colors.red)),
        ],
      ],
    );
  }
}


class _HeroSection extends StatelessWidget {
  final List<Recipe> recipes;
  const _HeroSection({super.key, required this.recipes});

  @override
  Widget build(BuildContext context) {
    const heroBlue = Color(0xFFE9F3FF);
    const accentOrange = Color(0xFFE86A33);

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    final heroRecipe = recipes.isNotEmpty ? recipes.first : null;

    void openHero() {
      if (heroRecipe == null) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RecipeDetailPage(recipeId: heroRecipe.id),
        ),
      );
    }

    final heroImageUrl =
        (heroRecipe != null && heroRecipe.imageUrls.isNotEmpty)
            ? heroRecipe.imageUrls.first
            : 'https://images.pexels.com/photos/4109996/pexels-photo-4109996.jpeg';

    final heroImage = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: heroRecipe == null ? null : openHero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: isDesktop ? 16 / 10 : 3 / 4,
            child: Image.network(heroImageUrl, fit: BoxFit.cover),
          ),
        ),
      ),
    );

    final infoCard = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 32,
        vertical: 36
      ),
      decoration: BoxDecoration(
        color: heroBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Neu entdecken',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 28,
                  color: Colors.black87,
                ),
          ),
          const SizedBox(height: 12),

          Text(
            heroRecipe?.name ?? 'Kein Rezept geladen',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: accentOrange,
                  height: 1.05,
                ),
          ),
          const SizedBox(height: 14),

          // Zeit + Schwierigkeit (aus deinem Model)
          Row(
            children: [
              const Icon(Icons.access_time, size: 18),
              const SizedBox(width: 6),
              Text(
                heroRecipe == null
                    ? '--'
                    : '${heroRecipe.cookHours > 0 ? '${heroRecipe.cookHours}h ' : ''}${heroRecipe.cookMinutes}min',
              ),
              const SizedBox(width: 16),
              const Icon(Icons.restaurant_menu, size: 18),
              const SizedBox(width: 6),
              Text(heroRecipe?.challenge.name ?? '--'),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              ElevatedButton(
                onPressed: heroRecipe == null ? null : openHero,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text('Rezept ansehen'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: heroRecipe == null ? null : () {
                  // TODO: später Merkliste/Favoriten
                },
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text('Zur Merkliste'),
              ),
            ],
          ),
        ],
      ),
    );

    if (isDesktop) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 5, child: heroImage),
            Expanded(flex: 2, child: infoCard),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heroImage,
        const SizedBox(height: 16),
        infoCard,
      ],
    );
  }
}




class _HeroInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroInfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[700]),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
        ),
      ],
    );
  }
}

class _HeroMetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroMetaItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF2D5D8C)),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D5D8C),
              ),
        ),
      ],
    );
  }
}




class _RecipeGrid extends StatelessWidget {
  final int limit;
  const _RecipeGrid({required this.limit});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1100
        ? 4
        : width >= 800
            ? 3
            : 2;

    return FutureBuilder<List<Recipe>>(
      future: RecipeService().getRecipes(limit: limit),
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
            child: Text('Fehler beim Laden: ${snapshot.error}'),
          );
        }

        final recipes = snapshot.data ?? [];
        if (recipes.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Keine Rezepte gefunden.'),
          );
        }

        // ✅ Höhe so, dass es nicht overflows (Bild 16/10 + Sterne + Titel)
        const cardHeight = 360.0;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisExtent: cardHeight,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final recipe = recipes[index];
            return RecipeCard(
              recipe: recipe,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecipeDetailPage(recipeId: recipe.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final my.Category category;
  final bool isDesktop;

  const _CategoryChip({
    required this.category,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final double size = isDesktop ? 64 : 56; // klein wie Homepage
    final url = category.headerImageUrl; // ✅ exakt wie Category Page (bucket existiert)

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CategoryRecipesPage(category: category),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: ClipOval(
              child: Image.network(
                url,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category.displayName,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}


class _TopRecipePlaceholderCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final VoidCallback onTap;

  const _TopRecipePlaceholderCard({
    required this.title,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 10),
          const _StaticStars(),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _StaticStars extends StatelessWidget {
  const _StaticStars();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.star, size: 16, color: Color(0xFFE86A33)),
        Icon(Icons.star, size: 16, color: Color(0xFFE86A33)),
        Icon(Icons.star, size: 16, color: Color(0xFFE86A33)),
        Icon(Icons.star, size: 16, color: Color(0xFFE86A33)),
        Icon(Icons.star, size: 16, color: Color(0xFFE86A33)),
      ],
    );
  }
}

class _PopularCategoriesSection extends StatelessWidget {
  const _PopularCategoriesSection();

  static const List<my.Category> _popular = [
    my.Category.pasta,
    my.Category.pizza,
    my.Category.vegan,
    my.Category.desserts,
    my.Category.smoothies,
    my.Category.breakfast,
  ];

  @override
  Widget build(BuildContext context) {
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _popular.map((cat) {
          return Expanded(
            child: _CategoryCircle(
              label: cat.displayName,
              imageUrl: cat.iconImageUrl,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CategoryRecipesPage(category: cat),
                  ),
                );
              },
            ),
          );
        }).toList(),
      ),


        const SizedBox(height: 12),

        TextButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoriesPage()),
            );
          },
          child: const Text('Alle Kategorien ansehen'),
        ),
      ],
    );
  }
}

class _CategoryCircle extends StatelessWidget {
  final String label;
  final String imageUrl;
  final VoidCallback onTap;

  const _CategoryCircle({
    required this.label,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const size = 120.0; 
    final url = imageUrl;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: ClipOval(
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, error, __) {
                  debugPrint('✗ Category image failed: $url');
                  debugPrint('  error: $error');
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image_not_supported),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
