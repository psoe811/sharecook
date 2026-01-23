import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

class RecipeImagesCarousel extends StatefulWidget {
  final List<String> images;

  const RecipeImagesCarousel({super.key, required this.images});

  @override
  State<RecipeImagesCarousel> createState() => _RecipeImagesCarouselState();
}

class _RecipeImagesCarouselState extends State<RecipeImagesCarousel> {
  late PageController _controller;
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
        // carousel
        SizedBox(
           height: MediaQuery.of(context).size.width < 460 ? 250 : 450,
          child: Stack(
            alignment: Alignment.center,
            children: [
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

              // left-hand switch
              if (images.length > 1)
                Positioned(
                  left: 10,
                  child: _arrowButton(
                    icon: Icons.arrow_back_ios_new,
                    onTap: () {
                      if (currentPage == 0) {
                        _controller.jumpToPage(images.length - 1);
                      } else {
                        _controller.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                  ),
                ),

              // right-hand point
              if (images.length > 1)
                Positioned(
                  right: 10,
                  child: _arrowButton(
                    icon: Icons.arrow_forward_ios,
                    onTap: () {
                      if (currentPage == images.length - 1) {
                        _controller.jumpToPage(0);
                      } else {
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

        // points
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
