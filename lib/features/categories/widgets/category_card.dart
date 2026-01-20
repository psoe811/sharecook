import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';


class RecipeCategoryCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final double? imageSize;
  final bool isDesktop;

  const RecipeCategoryCard({
    super.key,
    required this.title,
    required this.imageUrl,
    this.onTap,
    this.width,
    this.height,
    this.imageSize,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final double cardWidth = width ?? (isDesktop == true ? 220 : 180);
    final double cardHeight = height ?? (isDesktop == true ? 260 : 180);
    final double imgSize = imageSize ?? (isDesktop == true ? 220 : 170);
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
                width: imgSize,
                height: imgSize,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: imgSize,
                  height: imgSize,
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
