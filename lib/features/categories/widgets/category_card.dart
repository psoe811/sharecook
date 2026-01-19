import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';


class RecipeCategoryCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final VoidCallback? onTap;
  final bool isDesktop;

  const RecipeCategoryCard({
    super.key,
    required this.title,
    required this.imageUrl,
    this.onTap,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
     final double imageSize = isDesktop ? 220 : 170;
    final double cardWidth = isDesktop ? 220 : 180;
    final double cardHeight = isDesktop ? 260 : 180;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: cardWidth,
        height: cardHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipOval(
              child: Image.network(
                imageUrl,
                width: imageSize,
                height: imageSize,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: imageSize,
                  height: imageSize,
                  color: AppPalette.grey200,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
