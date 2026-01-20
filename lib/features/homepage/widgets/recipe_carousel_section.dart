import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'package:sharecook/models/recipe.dart';
import 'package:sharecook/features/homepage/widgets/recipe_card.dart';
import 'package:sharecook/features/recipes/pages/recipe_detail_page.dart';

class RecipeCarousel extends StatefulWidget {
  final List<Recipe> recipes;

  /// Mobile/Tablet: Breite einer Card (wird bei PageView nicht als Width verwendet,
  /// aber kannst du für spätere Versionen drin lassen)
  final double itemWidth;

  /// Abstand zwischen Cards
  final double gap;

  /// Höhe des Carousels
  final double height;

  /// Desktop: Pfeile + 3er-Seiten; Mobile/Tablet: PageView swipe
  final bool showArrows;

  /// Padding innerhalb des Carousels
  final EdgeInsets listPadding;

  final bool singleItemPage;

  const RecipeCarousel({
    super.key,
    required this.recipes,
    this.itemWidth = 260,
    this.gap = 24,
    this.height = 280,
    this.showArrows = true,
    this.listPadding = EdgeInsets.zero,
    this.singleItemPage = false,
  });

  @override
  State<RecipeCarousel> createState() => _RecipeCarouselState();
}

class _RecipeCarouselState extends State<RecipeCarousel> {
  static const int _itemsPerPage = 3;

  final PageController _pageController = PageController();

  int _currentPage = 0;

  int get _pageCount {
    final n = widget.recipes.length;
    return (n / _itemsPerPage).ceil().clamp(1, 9999);
  }

  void _openRecipe(BuildContext context, Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecipeDetailPage(recipeId: recipe.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.recipes.isEmpty) return const SizedBox.shrink();

    // =========================
    // DESKTOP: 3 pro Seite + Pfeile außerhalb
    // =========================
    if (widget.showArrows) {
      final showButtons = widget.recipes.length > _itemsPerPage;

      return SizedBox(
        height: widget.height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final arrowSpace = showButtons ? 56.0 : 0.0;
            final usableWidth = constraints.maxWidth -
                widget.listPadding.horizontal -
                (arrowSpace * 2);

            final cardWidth =
                (usableWidth - widget.gap * (_itemsPerPage - 1)) / _itemsPerPage;

            return Row(
              children: [
                // LEFT ARROW
                SizedBox(
                  width: arrowSpace,
                  child: showButtons
                      ? Center(
                          child: _ArrowButton(
                            icon: Icons.chevron_left,
                            onTap: _currentPage == 0
                                ? null
                                : () {
                                    _pageController.previousPage(
                                      duration:
                                          const Duration(milliseconds: 280),
                                      curve: Curves.easeOut,
                                    );
                                  },
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // CONTENT
                Expanded(
                  child: Padding(
                    padding: widget.listPadding,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (i) => setState(() => _currentPage = i),
                      itemCount: _pageCount,
                      itemBuilder: (context, pageIndex) {
                        final start = pageIndex * _itemsPerPage;
                        final end =
                            math.min(start + _itemsPerPage, widget.recipes.length);
                        final pageItems = widget.recipes.sublist(start, end);

                        final placeholders = _itemsPerPage - pageItems.length;

                        return Row(
                          children: [
                            for (int i = 0; i < pageItems.length; i++) ...[
                              SizedBox(
                                width: cardWidth,
                                child: RecipeCard(
                                  recipe: pageItems[i],
                                  onTap: () => _openRecipe(context, pageItems[i]),
                                ),
                              ),
                              if (i != pageItems.length - 1)
                                SizedBox(width: widget.gap),
                            ],
                            for (int p = 0; p < placeholders; p++) ...[
                              if (pageItems.isNotEmpty || p > 0)
                                SizedBox(width: widget.gap),
                              SizedBox(width: cardWidth),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // RIGHT ARROW
                SizedBox(
                  width: arrowSpace,
                  child: showButtons
                      ? Center(
                          child: _ArrowButton(
                            icon: Icons.chevron_right,
                            onTap: (_currentPage >= _pageCount - 1)
                                ? null
                                : () {
                                    _pageController.nextPage(
                                      duration:
                                          const Duration(milliseconds: 280),
                                      curve: Curves.easeOut,
                                    );
                                  },
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            );
          },
        ),
      );
    }

    // =========================
// MOBILE/TABLET: PageView + mittige Overlay-Pfeile
// =========================
final showButtons = widget.recipes.length > 1;

return SizedBox(
  height: widget.height,
  child: Stack(
    alignment: Alignment.center, // ✅ WICHTIG
    children: [
      // CONTENT
      PageView.builder(
        controller: _pageController,
        physics: const PageScrollPhysics(),
        padEnds: false,
        itemCount: widget.recipes.length,
        onPageChanged: (i) => setState(() => _currentPage = i),
        itemBuilder: (context, index) {
          final recipe = widget.recipes[index];

          return Center( // ✅ Card bestimmt die vertikale Mitte
            child: InkWell(
              onTap: () => _openRecipe(context, recipe),
              child: IgnorePointer(
                ignoring: true,
                child: RecipeCard(
                  recipe: recipe,
                  onTap: () {},
                ),
              ),
            ),
          );
        },
      ),

      // LEFT ARROW
      if (showButtons)
        Positioned(
          left: 8,
          child: _ArrowButton(
            icon: Icons.chevron_left,
            onTap: _currentPage == 0
                ? null
                : () {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                    );
                  },
          ),
        ),

      // RIGHT ARROW
      if (showButtons)
        Positioned(
          right: 8,
          child: _ArrowButton(
            icon: Icons.chevron_right,
            onTap: _currentPage >= widget.recipes.length - 1
                ? null
                : () {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                    );
                  },
          ),
        ),
    ],
  ),
);

  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _ArrowButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Opacity(
          opacity: disabled ? 0.35 : 1.0,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, size: 26),
          ),
        ),
      ),
    );
  }
}
