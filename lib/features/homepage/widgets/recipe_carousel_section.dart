import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sharecook/models/recipe.dart';
import 'package:sharecook/features/homepage/widgets/recipe_card.dart';
import 'package:sharecook/features/recipes/pages/recipe_detail_page.dart';

class RecipeCarousel extends StatefulWidget {
  final List<Recipe> recipes;

  /// Mobile/Tablet: Breite einer Card
  final double itemWidth;

  /// Abstand zwischen Cards
  final double gap;

  /// Höhe des Carousels
  final double height;

  /// Desktop: Pfeile + 3er-Seiten; Mobile/Tablet: freies Scrollen
  final bool showArrows;

  /// Padding innerhalb des Carousels (kommt bei dir meist von außen)
  final EdgeInsets listPadding;

  const RecipeCarousel({
    super.key,
    required this.recipes,
    this.itemWidth = 260,
    this.gap = 24,
    this.height = 280,
    this.showArrows = true,
    this.listPadding = EdgeInsets.zero,
  });

  @override
  State<RecipeCarousel> createState() => _RecipeCarouselState();
}

class _RecipeCarouselState extends State<RecipeCarousel> {
  static const int _itemsPerPage = 3;

  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();

  int _currentPage = 0;

  int get _pageCount {
    final n = widget.recipes.length;
    return (n / _itemsPerPage).ceil().clamp(1, 9999);
  }

  void _goToPage(int page) {
    final target = page.clamp(0, _pageCount - 1);
    if (!_pageController.hasClients) return;

    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );

    setState(() => _currentPage = target);
  }

  void _nextPage() => _goToPage(_currentPage + 1);
  void _prevPage() => _goToPage(_currentPage - 1);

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
      // Wenn <= 3 Rezepte, keine Pfeile nötig
      final showButtons = widget.recipes.length > _itemsPerPage;

      return SizedBox(
        height: widget.height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Wir reservieren links/rechts Platz für Pfeile, damit nichts über die Bilder liegt.
            final arrowSpace = showButtons ? 56.0 : 0.0; // 44 Button + Luft
            final usableWidth = constraints.maxWidth
                - widget.listPadding.horizontal
                - (arrowSpace * 2);

            final cardWidth =
                (usableWidth - widget.gap * (_itemsPerPage - 1)) / _itemsPerPage;

            return Row(
              children: [
                // LEFT ARROW (außerhalb)
                SizedBox(
                  width: arrowSpace,
                  child: showButtons
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          // 👇 Pfeil nach oben schieben, damit er auf Bildmitte sitzt
                          padding: EdgeInsets.only(bottom: widget.height * 0.20),
                          child: _ArrowButton(
                            icon: Icons.chevron_left,
                            onTap: _currentPage == 0 ? null : _prevPage,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),

                ),

                // CONTENT (PageView)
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

                            // Platzhalter auf der letzten Seite, damit die Cards NICHT auseinandergezogen werden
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

                // RIGHT ARROW (außerhalb)
                SizedBox(
                  width: arrowSpace,
                  child: showButtons
                    ? Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: widget.height * 0.20),
                          child: _ArrowButton(
                            icon: Icons.chevron_right,
                            onTap: _currentPage >= _pageCount - 1 ? null : _nextPage,
                          ),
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
    // MOBILE/TABLET: freies horizontales Scrollen
    // =========================
    return SizedBox(
      height: widget.height,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: widget.listPadding,
        itemCount: widget.recipes.length,
        separatorBuilder: (_, __) => SizedBox(width: widget.gap),
        itemBuilder: (context, index) {
          final recipe = widget.recipes[index];
          return SizedBox(
            width: widget.itemWidth,
            child: RecipeCard(
              recipe: recipe,
              onTap: () => _openRecipe(context, recipe),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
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
