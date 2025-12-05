// lib/features/recipes/pages/home_page.dart
import 'package:flutter/material.dart';
import '../../../shared/widgets/app_navigation/app_navigation.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppNavigation(),
      body: const Center (child: Text('Homepage Content')),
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
          // Hero-Bereich Platzhalter
          Container(
            height: 260,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: Text('Hero / Neu entdecken')),
          ),
          const SizedBox(height: 32),

          Text(
            'Top-Rezepte diese Woche',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          _PlaceholderGrid(),

          const SizedBox(height: 32),
          Text(
            'Die Hits des Monats',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          _PlaceholderGrid(),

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
          _PlaceholderGrid(),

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

class _PlaceholderGrid extends StatelessWidget {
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
                        Icon(Icons.star_border, size: 14, color: Colors.orange),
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
