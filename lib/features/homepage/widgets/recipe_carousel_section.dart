import 'package:flutter/material.dart';
import 'package:sharecook/models/recipe.dart';
import 'package:sharecook/features/meal_planner/widgets/recipe_card.dart';
import 'package:sharecook/features/recipes/pages/recipe_detail_page.dart';


class RecipeCarousel extends StatefulWidget {
  final List<Recipe> recipes;

  /// Breite einer Card im Carousel (Desktop Look)
  final double itemWidth;

  /// Abstand zwischen Cards
  final double gap;

  /// Höhe des Carousels (muss zu deiner RecipeCard passen)
  final double height;

  const RecipeCarousel({
    super.key,
    required this.recipes,
    this.itemWidth = 260,
    this.gap = 24,
    this.height = 280,
  });

  @override
  State<RecipeCarousel> createState() => _RecipeCarouselState();
}

class _RecipeCarouselState extends State<RecipeCarousel> {
  final ScrollController _controller = ScrollController();

  void _scrollBy(double delta) {
    if (!_controller.hasClients) return;

    final target = (_controller.offset + delta).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );

    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.recipes.isEmpty) {
      return const SizedBox.shrink();
    }

    // wie weit ein "Klick" scrollt (ungefähr 2 Cards)
    final step = (widget.itemWidth + widget.gap) * 2;

    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          // List
          Positioned.fill(
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 48),
              itemCount: widget.recipes.length,
              separatorBuilder: (_, __) => SizedBox(width: widget.gap),
              itemBuilder: (context, index) {
                final recipe = widget.recipes[index];
                return SizedBox(
                  width: widget.itemWidth,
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
          ),

          // Left Arrow
          Positioned(
            left: 0,
            top: (widget.height - 44) / 2,
            child: _ArrowButton(
              icon: Icons.chevron_left,
              onTap: () => _scrollBy(-step),
            ),
          ),

          // Right Arrow
          Positioned(
            right: 0,
            top: (widget.height - 44) / 2,
            child: _ArrowButton(
              icon: Icons.chevron_right,
              onTap: () => _scrollBy(step),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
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
    );
  }
}
