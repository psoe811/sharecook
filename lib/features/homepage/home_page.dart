import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/features/homepage/widgets/recipe_carousel_section.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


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
import 'package:sharecook/features/favorites/services/favorites_service.dart';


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
    final isMobile = w < 600;

    // ✅ Nur Mobile soll mehr Luft zwischen Überschrift & Content bekommen
    final double titleToContentGap = isMobile ? 24.0 : 16.0;

    return SingleChildScrollView(
      child: Column(
        children: [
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
                        if (recipes.isEmpty) return const SizedBox.shrink();

                        return _HeroSection(recipes: recipes);
                      },
                    ),

                    const SizedBox(height: 72),

                    // ✅ TOP-REZEPTE
                    Text(
                      'Top-Rezepte diese Woche',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    SizedBox(height: titleToContentGap),
                    _TopRecipesSection(isDesktop: isDesktop),

                    const SizedBox(height: 32),

                    // ✅ QUICK & EASY
                    Text(
                      'Schnell & einfach (≤ 30min)',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    SizedBox(height: titleToContentGap),
                    const _QuickAndEasyGrid(),

                    SizedBox(height: isMobile ? 56 : 32),


                    // ✅ KATEGORIEN
                    Text(
                      'Beliebte Kategorien',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    SizedBox(height: titleToContentGap),
                    const _PopularCategoriesSection(),

                    const SizedBox(height: 80),

                    // ✅ NEUESTE REZEPTE
                    Text(
                      'Neueste Rezepte',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    SizedBox(height: titleToContentGap),
                    const _FreshRecipesSection(),
                  ],
                ),
              ),
            ),
          ),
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

        final isMobile = MediaQuery.of(context).size.width < 700;

        final itemWidth = isMobile
            ? MediaQuery.of(context).size.width - 32 // volle Breite auf Mobile
            : 320.0;

        return RecipeCarousel(
          recipes: recipes,
          itemWidth: itemWidth,
          height: isMobile ? 340 : 360,
          gap: isMobile ? 12 : 24,
          showArrows: !isMobile, // Desktop: Pfeile, Mobile: Swipe
          listPadding: const EdgeInsets.symmetric(horizontal: 16),
          singleItemPage: isMobile,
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
            childAspectRatio: 0.90, // <-- feinjustierbar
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
      final first =
          await RecipeService().getAllRecipes(limit: _initialLoad, offset: 0);
      setState(() {
        _recipes.addAll(first);
        _hasMore = first.length == _initialLoad;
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
        offset: _recipes.length,
      );

      setState(() {
        _recipes.addAll(next);
        _hasMore = next.length == _pageSize;
      });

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

    final isMobile = width < 600;

    final crossAxisCount = width >= 1100
        ? 4
        : width >= 800
            ? 3
            : 2;

    // ✅ Fix gegen "Riesen-Lücken" auf Mobile
    final double cardHeight = isMobile ? 270.0 : 360.0;

    // Optional: etwas weniger spacing auf Mobile
    final double spacing = 16.0;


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
            childAspectRatio: 0.90, // ✅ wie Quick&Easy (ggf. 0.95 auf Mobile)
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),

          itemBuilder: (context, index) {
            final recipe = _recipes[index];
            return Align(
              alignment: Alignment.topLeft, // ✅ lässt Card NICHT die volle Zellenhöhe füllen
              child: RecipeCard(
                recipe: recipe,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailPage(recipeId: recipe.id),
                    ),
                  );
                },
              ),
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
    final isMobile = width < 600; 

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

    
    final Widget heroImageChild = isDesktop
        ? AspectRatio(
            aspectRatio: 16 / 10, 
            child: Image.network(heroImageUrl, fit: BoxFit.cover),
          )
        : SizedBox(
            height: isMobile ? 260 : 320, 
            child: Image.network(heroImageUrl, fit: BoxFit.cover),
          );

    final heroImage = Material(
  color: Colors.transparent,
  child: InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: heroRecipe == null ? null : openHero,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: isDesktop ? null : (isMobile ? 360 : 420), // ✅ HIER länger
        child: AspectRatio(
          aspectRatio: isDesktop ? 16 / 10 : 16 / 10, // egal auf Mobile, Höhe steuert
          child: Image.network(heroImageUrl, fit: BoxFit.cover),
        ),
      ),
    ),
  ),
);


    final infoCard = Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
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
                onPressed: heroRecipe == null
                    ? null
                    : () async {
                        final user = Supabase.instance.client.auth.currentUser;

                        if (user == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bitte zuerst einloggen.'),
                            ),
                          );
                          return;
                        }

                        final favoritesService = FavoritesService();
                        final recipeId = heroRecipe.id.toString();

                        final alreadyFavorite = await favoritesService.isFavorite(
                          userId: user.id,
                          recipeId: recipeId,
                        );

                        if (alreadyFavorite) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Rezept ist bereits in deiner Merkliste'),
                            ),
                          );
                          return;
                        }

                        await favoritesService.addToFavorites(
                          userId: user.id,
                          recipeId: recipeId,
                        );

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Zur Merkliste hinzugefügt'),
                          ),
                        );
                      },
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
        const SizedBox(height: 8),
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
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    // 📱 Mobile: nur 4 Kategorien
    final visibleCategories =
        isDesktop ? _popular : _popular.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDesktop)
          // 🖥 Desktop: alle Kategorien breit verteilt
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: visibleCategories.map((cat) {
              return Expanded(
                child: _CategoryCircle(
                  label: cat.displayName,
                  imageUrl: cat.iconImageUrl,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CategoryRecipesPage(category: cat),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          )
        else
          // 📱 Mobile: 4 kleine Kreise, viel Luft
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 28,     // 🔥 mehr Luft horizontal
              runSpacing: 20,  // 🔥 mehr Luft vertikal
              children: visibleCategories.map((cat) {
                return SizedBox(
                  width: 64, // 🔥 kleiner als vorher (72)
                  child: _CategoryCircle(
                    label: cat.displayName,
                    imageUrl: cat.iconImageUrl,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CategoryRecipesPage(category: cat),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
            ),

          ),
            

        const SizedBox(height: 16),

        // 👉 bewusst der einzige Weg zu allen Kategorien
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
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    // 🔥 Größe sauber nach Gerät
    final double size = isDesktop ? 120 : 64;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Echter Kreis
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade200,
              boxShadow: [
                BoxShadow(
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                  color: Colors.black.withOpacity(0.08),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return const Icon(
                  Icons.image_not_supported,
                  size: 24,
                  color: Colors.grey,
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // ✅ Label kompakt & sauber
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
