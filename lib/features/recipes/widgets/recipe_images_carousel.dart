import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// A responsive image carousel widget for displaying recipe images.
///
/// This widget displays multiple recipe images in a swipeable carousel
/// with navigation controls and visual indicators. It includes:
/// - Horizontal swipe navigation
/// - Arrow buttons for manual navigation
/// - Dot indicators showing current position
/// - Automatic fallback to default image if no images provided
/// - Responsive height based on screen width
/// - Loading and error states for images
///
/// The carousel supports infinite scrolling (wrapping) when reaching
/// the beginning or end of the image list.
///
/// Example usage:
/// ```dart
/// RecipeImagesCarousel(
///   images: recipe.imageUrls,
/// )
/// ```
class RecipeImagesCarousel extends StatefulWidget {
  /// List of image URLs to display in the carousel.
  ///
  /// Each URL should point to a valid image resource.
  /// If the list is empty, a default recipe image will be displayed.
  /// Images are loaded asynchronously with loading indicators.
  final List<String> images;

  /// Creates a [RecipeImagesCarousel] widget.
  ///
  /// The [images] parameter is required and specifies the URLs to display.
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeImagesCarousel({super.key, required this.images});

  @override
  State<RecipeImagesCarousel> createState() => _RecipeImagesCarouselState();
}

/// The state class for [RecipeImagesCarousel].
///
/// Manages:
/// - Page controller for carousel navigation
/// - Current page index tracking
/// - Navigation logic (next/previous with wrap-around)
/// - Arrow button visibility
class _RecipeImagesCarouselState extends State<RecipeImagesCarousel> {
  /// Controller for managing page navigation in the carousel.
  ///
  /// Handles page transitions, jump-to-page operations,
  /// and provides smooth animation between images.
  late PageController _controller;

  /// The index of the currently displayed image.
  ///
  /// Ranges from 0 to `images.length - 1`.
  /// Used to highlight the corresponding dot indicator
  /// and control navigation logic.
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images.isEmpty
        ? [
            "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/defoultRecipePhoto.png"
          ]
        : widget.images;

    return Column(
      children: [
        // Main carousel area
        SizedBox(
          // Responsive height: smaller on narrow screens, larger on wide screens
           height: MediaQuery.of(context).size.width < 460 ? 250 : 450,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Page view for image swiping
              PageView.builder(
                controller: _controller,
                itemCount: images.length,
                onPageChanged: (index) {
                  setState(() => currentPage = index);
                },
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      images[index],
                      fit: BoxFit.scaleDown,
                      width: double.infinity,
                      loadingBuilder: (context, child, loading) {
                        if (loading == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (_, _, _) =>
                          const Center(child: Icon(Icons.broken_image, size: 40)),
                    ),
                  );
                },
              ),

              // Left navigation arrow (only shown if multiple images)
              if (images.length > 1)
                Positioned(
                  left: 10,
                  child: _arrowButton(
                    icon: Icons.arrow_back_ios_new,
                    onTap: () {
                      if (currentPage == 0) {
                        // Wrap to last image
                        _controller.jumpToPage(images.length - 1);
                      } else {
                        // Go to previous image
                        _controller.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                  ),
                ),

              // Right navigation arrow (only shown if multiple images)
              if (images.length > 1)
                Positioned(
                  right: 10,
                  child: _arrowButton(
                    icon: Icons.arrow_forward_ios,
                    onTap: () {
                      if (currentPage == images.length - 1) {
                        // Wrap to first image
                        _controller.jumpToPage(0);
                      } else {
                        // Go to next image
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Dot indicators (only shown if multiple images)
        if (images.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: currentPage == index ? 14 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: currentPage == index
                      ? AppPalette.primary
                      : AppPalette.primaryWithAlpha(0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Builds a styled arrow button for carousel navigation.
  ///
  /// Creates a circular button with semi-transparent background
  /// and a centered icon for navigation.
  ///
  /// - [icon]: The icon to display (typically arrow icons)
  /// - [onTap]: Callback function executed when the button is tapped
  ///
  /// Returns a [Widget] representing a navigation arrow button.
  Widget _arrowButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.4),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: AppPalette.white, size: 20),
        ),
      ),
    );
  }
}
