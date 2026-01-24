import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';
import '../../../shared/enums/category_type.dart';
import '../../categories/widgets/category_card.dart';

/// Homepage section showing a curated set of popular recipe categories.
///
/// The section displays a fixed list of categories (e.g. pasta, pizza, vegan)
/// and renders them as a responsive grid of circular category cards.
///
/// ## Features
/// - Curated category list defined in [_popular]
/// - Responsive grid (desktop shows more columns than mobile)
/// - Dynamic card sizing based on the available width (via [LayoutBuilder])
/// - Hover feedback on the section title (desktop)
/// - Navigation:
///   - tapping the header opens the categories overview page
///   - tapping a card opens the recipes for that category
class PopularCategoriesSection extends ConsumerStatefulWidget {
  /// Creates the "Popular Categories" homepage section.
  const PopularCategoriesSection({super.key});

  @override
  ConsumerState<PopularCategoriesSection> createState() =>
      _PopularCategoriesSectionState();
}

/// State for [PopularCategoriesSection].
///
/// Stores a fixed curated category list and handles hover feedback for the header.
class _PopularCategoriesSectionState
    extends ConsumerState<PopularCategoriesSection> {
  /// Curated set of categories highlighted on the homepage.
  static const List<Category> _popular = [
    Category.pasta,
    Category.pizza,
    Category.vegan,
    Category.desserts,
    Category.smoothies,
    Category.breakfast,
  ];

  /// Tracks hover state for the section title (desktop only).
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;
    final titlePadding = isDesktop ? 20.0 : 22.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/categories');
            },
            child: Container(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Beliebte Kategorien',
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
        SizedBox(height: titlePadding),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = isDesktop ? 6 : 3;
            final totalSpacing =
                (crossAxisCount - 1) * (isDesktop ? 10.0 : 2.0);
            final availableWidthForCards = constraints.maxWidth - totalSpacing;
            final cardWidth = availableWidthForCards / crossAxisCount;
            final cardHeight = cardWidth;
            final imageSize = cardWidth * 0.65;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _popular.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: isDesktop ? 5 : 16,
                mainAxisSpacing: isDesktop ? 10 : 20,
              ),
              itemBuilder: (context, index) {
                final category = _popular[index];

                return SizedBox(
                  width: cardWidth,
                  height: cardHeight,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(100),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/category-recipes',
                          arguments: category,
                        );
                      },
                      child: RecipeCategoryCard(
                        title: category.displayName,
                        imageUrl: _categoryImageUrl(category),
                        width: cardWidth,
                        height: cardHeight,
                        imageSize: imageSize,
                        isDesktop: isDesktop,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  /// Generates the Supabase storage URL for the small category header image.
  ///
  /// Images are stored under `category-headers` and follow the naming pattern
  /// `{categoryName}Small.png`.
  String _categoryImageUrl(Category category) {
    return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/category-headers/${category.name}Small.png';
  }
}
