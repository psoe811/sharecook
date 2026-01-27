import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// A card widget for displaying recipe categories with circular images.
///
/// Used in the categories page and homepage to show recipe category (Breakfast,
/// Lunch, Dinner, etc.) with a circular image and title. Automatically
/// adjusts sizes for desktop and mobile layouts.
///
/// ## Features
/// - Responsive sizing (different dimensions for desktop/mobile)
/// - Circular image container with error handling
/// - Optional tap callback for navigation
///
/// ## Usage Example
/// ```dart
/// RecipeCategoryCard(
///   title: 'Breakfast',
///   imageUrl: 'https://.../breakfast.png',
///   isDesktop: true,
///   onTap: () => navigateToCategory('breakfast'),
/// )
/// ```
class RecipeCategoryCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final double? imageSize;
  final bool isDesktop;

  /// Creates a recipe category card.
  ///
  /// [title] Category name to display (e.g., "Breakfast")
  /// [imageUrl] URL of the category image (circular format)
  /// [onTap] Optional callback when the card is tapped
  /// [width] Custom card width (optional, auto-calculated if null)
  /// [height] Custom card height (optional, auto-calculated if null)
  /// [imageSize] Custom image size (optional, auto-calculated if null)
  /// [isDesktop] Whether to use desktop (true) or mobile (false) sizing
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
            // Circular category image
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

            // Category title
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
