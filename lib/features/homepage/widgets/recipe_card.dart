import 'package:flutter/material.dart';
import 'package:sharecook/models/recipe.dart';

/// Compact recipe preview card used in search results.
///
/// This variant is optimized for dense grid layouts and focuses on
/// image, title and rating only. It intentionally omits additional
/// meta information to keep search results visually lightweight.
class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback? onTap;

  const RecipeCard({
    super.key,
    required this.recipe,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title =
        recipe.name.trim().isEmpty ? 'Unbenanntes Rezept' : recipe.name.trim();
    final imageUrl =
        recipe.imageUrls.isNotEmpty ? recipe.imageUrls.first.trim() : null;
    final rating = recipe.rating.isNaN ? 0.0 : recipe.rating.clamp(0.0, 5.0);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: imageUrl == null || imageUrl.isEmpty
                ? Container(
                    color: Colors.grey.shade300,
                    child: const Center(child: Icon(Icons.image, size: 32)),
                  )
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: Colors.grey.shade300,
                      child: const Center(child: Icon(Icons.broken_image)),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        _RatingStars(rating: rating),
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
    );

    // - Kein Align, das "komische" freie Fläche mitklickbar macht
    // - InkWell wird auf die echte Content-Größe begrenzt
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          // Ink sorgt dafür, dass Ripple korrekt innerhalb der Größe bleibt
          child: content,
        ),
      ),
    );
  }
}

class _RatingStars extends StatelessWidget {
  final double rating;
  const _RatingStars({required this.rating});

  @override
  Widget build(BuildContext context) {
    final fullStars = rating.floor();
    final hasHalf = (rating - fullStars) >= 0.5;

    return Row(
      children: List.generate(5, (i) {
        IconData icon;
        if (i < fullStars) {
          icon = Icons.star;
        } else if (i == fullStars && hasHalf) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star_border;
        }

        return Icon(
          icon,
          size: 16,
          color: const Color(0xFFE86A33),
        );
      }),
    );
  }
}
