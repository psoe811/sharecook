import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/recipe.dart';
import '../recipes/services/recipe_service.dart';
import '../meal_planner/widgets/recipe_card.dart';
import '../recipes/pages/recipe_detail_page.dart';


import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';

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
    // Hier: Figma-Layout – aktuell nur Platzhalter
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HeroSection(),
          const SizedBox(height: 32),

          



          Text(
            'Top-Rezepte diese Woche',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          const _TopRecipesSection(),

          const SizedBox(height: 32),
          Text(
            'Die Hits des Monats',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          const _PlaceholderGrid(),

          const SizedBox(height: 32),
          Text(
            'Beliebte Kategorien',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: const [
              _CategoryChip(label: 'Pasta'),
              _CategoryChip(label: 'Pizza'),
              _CategoryChip(label: 'Vegan'),
              _CategoryChip(label: 'Desserts'),
              _CategoryChip(label: 'Smoothies'),
              _CategoryChip(label: 'Frühstück'),
            ],
          ),

          const SizedBox(height: 32),
          Text(
            'Frische Rezepte',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          const _PlaceholderGrid(),

          const SizedBox(height: 32),
          Center(
            child: OutlinedButton(
              onPressed: () {},
              child: const Text('Mehr laden'),
            ),
          ),

          const SizedBox(height: 48),
          // Footer kannst du später extra als Widget auslagern
          Divider(color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            '© 2025 ShareCook – All rights reserved',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    const heroBlue = Color(0xFFE9F3FF);
    const accentOrange = Color(0xFFE86A33);

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    // HERO IMAGE
    final heroImage = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: isDesktop ? 16 / 10 : 3 / 4,
        child: Image.network(
          'https://images.pexels.com/photos/4109996/pexels-photo-4109996.jpeg',
          fit: BoxFit.cover,
        ),
      ),
    );

    // INFO CARD (rechts / unten)
    final infoCard = Container(
      padding: const EdgeInsets.all(28),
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
            'Erdbeer Cream\nCheesecake',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: accentOrange,
                  height: 1.05,
                ),
          ),
          const SizedBox(height: 16),

          Text(
            'Cremiger Cheesecake mit frischen Erdbeeren – perfekt für den nächsten Brunch oder als Dessert.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[700],
                ),
          ),
          const SizedBox(height: 14),

          const Row(
            children: [
              _HeroMetaItem(
                icon: Icons.access_time,
                label: '45 MIN',
              ),
              SizedBox(width: 16),
              _HeroMetaItem(
                icon: Icons.restaurant_menu,
                label: 'Mittel',
              ),
            ],
          ),

          const SizedBox(height: 20),

          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Icon(Icons.arrow_forward, size: 18),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              ElevatedButton(
                onPressed: () {},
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
                onPressed: () {},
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

    // DESKTOP: Bild & Info exakt gleiche Höhe
    if (isDesktop) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: heroImage),
            Expanded(flex: 2, child: infoCard),
          ],
        ),
      );
    }

    // MOBILE: untereinander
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




class _PlaceholderGrid extends StatelessWidget {
  const _PlaceholderGrid();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1100
        ? 4
        : width >= 800
            ? 3
            : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisExtent: 220,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (context, index) {
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Container(
                  color: Colors.grey.shade300,
                  child: const Center(child: Text('Bild')),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.star, size: 14, color: Colors.orange),
                        Icon(Icons.star, size: 14, color: Colors.orange),
                        Icon(Icons.star, size: 14, color: Colors.orange),
                        Icon(Icons.star, size: 14, color: Colors.orange),
                        Icon(Icons.star_border,
                            size: 14, color: Colors.orange),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Rezepttitel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: Colors.grey.shade300,
          child: const Icon(Icons.fastfood),
        ),
        const SizedBox(height: 4),
        Text(label),
      ],
    );
  }
}

class _TopRecipesSection extends StatefulWidget {
  const _TopRecipesSection();

  @override
  State<_TopRecipesSection> createState() => _TopRecipesSectionState();
}

class _TopRecipesSectionState extends State<_TopRecipesSection> {
  late Future<List<Recipe>> _future;

  @override
  void initState() {
    super.initState();
    _future = RecipeService().getRecipes(limit: 3);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1000 ? 3 : width >= 650 ? 2 : 1;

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

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 28,
            mainAxisSpacing: 28,
            childAspectRatio: 0.85,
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

