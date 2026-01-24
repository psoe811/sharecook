import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../widgets/category_card.dart'; 
import '../../../shared/enums/category_type.dart'; 
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';

/// Border radius used for category card tap targets.
const _defaultRadius = BorderRadius.all(Radius.circular(100));

/// Displays all recipe categories in a responsive grid layout.
///
/// This page shows all available recipe categories (e.g., Breakfast, Lunch,
/// Dinner, Desserts) in a grid format. Users can tap any category to navigate
/// to its recipe list. The layout automatically adapts between desktop
/// (4-column grid) and mobile (2-column grid) views.
///
/// ## Features
/// - Responsive grid layout (4 columns on desktop, 2 on mobile)
/// - Adaptive navigation (desktop navigation bar / mobile drawer)
/// - Category images fetched from Supabase storage
/// - Smooth hover effects with custom cursor
/// - Consistent footer across all screen sizes
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    final categories = Category.allCategories;
    
    // Desktop layout
    if (nav.isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            nav.widget,

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                    padding: const EdgeInsets.only(
                      left: 100,
                      right: 100,
                      bottom: 100,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PageHeader(title: 'Kategorien'),
                        const SizedBox(height: 64),
                        _buildGrid(
                          context,
                          categories,
                          isDesktop: true,
                        ),
                      ],
                    ),
                  ),
                  const ResponsiveFooter(),
                 ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Mobile layout
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(title: 'Kategorien'),
                  const SizedBox(height: 24),
                  _buildGrid(
                    context,
                    categories,
                    isDesktop: false,
                  ),
                ],
              ),
            ),
            const ResponsiveFooter(),
         ]
        )    
      ),
    );
  }

  /// Builds a responsive grid of category cards.
  ///
  /// Creates a grid layout that adapts based on screen size:
  /// - Desktop: 4 columns with larger spacing
  /// - Mobile: 2 columns with compact spacing
  ///
  /// Each card is tappable and navigates to the corresponding
  /// category recipes page.
  ///
  /// [context] Build context for navigation
  /// [categories] List of categories to display
  /// [isDesktop] Whether to use desktop or mobile layout
  Widget _buildGrid(
    BuildContext context,
    List<Category> categories, {
    required bool isDesktop,
  }) {
    final childAspectRatio = isDesktop ? 1 / 1.1 :  0.75;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 4 : 2,
        crossAxisSpacing: isDesktop ? 50 : 30,
        mainAxisSpacing: isDesktop ? 50 : 20,
        childAspectRatio: childAspectRatio,
      ),
      itemBuilder: (_, index) {
        final category = categories[index];

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: InkWell(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/category-recipes',
                arguments: category,
              );
            },
            borderRadius: _defaultRadius,
            child: RecipeCategoryCard(
              title: category.displayName,
              imageUrl: _categoryImageUrl(category),
              isDesktop: isDesktop,
            ),
          ),
        );
      },
    );
  }

  /// Generates the Supabase storage URL for a category's image.
  ///
  /// Constructs the URL path based on the category's name.
  /// Images are stored in Supabase Storage under the 'categories' folder.
  ///
  /// Example: 'breakfast' returns URL for 'breakfast.png'
  ///
  /// [category] The category to get the image URL for
  /// Returns: Complete Supabase storage URL for the category image
  String _categoryImageUrl(Category category) {
    return
        'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/categories/${category.name}.png';
  }
}
