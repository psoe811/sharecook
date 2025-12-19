import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../widgets/category_card.dart'; 
import '../../../shared/enums/category_type.dart'; 

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final categories = Category.allCategories;
    

    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 100,
                    vertical: 30,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 64),
                      _buildGrid(
                        context,
                        categories,
                        isDesktop: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Mobile
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildGrid(
                context,
                categories,
                isDesktop: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  
  // Header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text(
          'Kategorien',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(height: 2, color: Colors.grey.shade300),
      ],
    );
  }

  // Grid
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
            borderRadius: BorderRadius.circular(100),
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

  // Supabase image mapping
  String _categoryImageUrl(Category category) {
    return
        'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/categories/${category.name}.png';
  }
}
