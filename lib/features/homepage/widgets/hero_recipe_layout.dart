import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/recipe.dart';
import '../../recipes/pages/recipe_detail_page.dart';
import '../../../core/device/device_type.dart';
import '../../../core/device/device_provider.dart';
import '../../../shared/widgets/challenge_level_icon.dart';
import '../../../shared/widgets/time_formatter.dart';

/// Responsive hero card used on the homepage to highlight a single recipe.
///
/// The hero displays a large image and key meta information (cook time and
/// challenge level) and provides a prominent entry point to the recipe details.
///
/// ## Features
/// - Desktop vs. mobile layout (image + info side-by-side vs. stacked)
/// - Fallback image when the recipe has no image URLs
/// - Navigation to [RecipeDetailPage] when the user taps the arrow button
class HeroRecipe extends ConsumerWidget {
  ///Recipe to be featured in the hero.
  final Recipe recipe;

  /// Creates a hero card for a given [recipe].
  const HeroRecipe({super.key, required this.recipe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceType = ref.watch(deviceProvider);

    final imageUrl = recipe.imageUrls.isNotEmpty
        ? recipe.imageUrls.first
        : 'https://images.pexels.com/photos/4109996/pexels-photo-4109996.jpeg';

    /// Opens the recipe detail page for the featured recipe.
    void openRecipe() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RecipeDetailPage(recipeId: recipe.id),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: AppPalette.heroBlue,
        child: deviceType == DeviceType.desktop
            ? LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;

                  final height = width * 0.45;

                  return SizedBox(
                    height: height.clamp(420, 560),
                    child: _DesktopHero(
                      imageUrl: imageUrl,
                      recipe: recipe,
                      onOpen: openRecipe,
                    ),
                  );
                },
              )
            : _MobileHero(
                imageUrl: imageUrl,
                recipe: recipe,
                onOpen: openRecipe,
              ),
      ),
    );
  }
}

/// Desktop layout for [HeroRecipe].
///
/// Renders the hero in a horizontal split:
/// - left: recipe image
/// - right: [ _HeroInfo ] with title, meta information and CTA
class _DesktopHero extends StatelessWidget {
  final String imageUrl;
  final Recipe recipe;
  final VoidCallback onOpen;

  const _DesktopHero({
    required this.imageUrl,
    required this.recipe,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 61,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
            ),
          ),

          Expanded(
            flex: 39,
            child: _HeroInfo(
              recipe: recipe,
              onOpen: onOpen,
            ),
          ),
        ],
      ),
    );
  }
}

/// Mobile layout for [HeroRecipe].
///
/// Renders the hero stacked vertically:
/// - top: image
/// - bottom: [ _HeroInfo ]
class _MobileHero extends StatelessWidget {
  final String imageUrl;
  final Recipe recipe;
  final VoidCallback onOpen;

  const _MobileHero({
    required this.imageUrl,
    required this.recipe,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final targetHeight = 476.0;

        return SizedBox(
          height: targetHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 54,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                ),
              ),

              Expanded(
                flex: 46,
                child: _HeroInfo(
                  recipe: recipe,
                  onOpen: onOpen,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Information panel used inside [HeroRecipe].
///
/// Displays:
/// - a small label ("Discover new")
/// - the recipe title
/// - meta information (cook time + challenge level)
/// - a call-to-action arrow button
///
/// On desktop, the arrow supports a hover state for better affordance.
class _HeroInfo extends ConsumerStatefulWidget {
  final Recipe recipe;
  final VoidCallback onOpen;

  const _HeroInfo({
    required this.recipe,
    required this.onOpen,
  });

  @override
  ConsumerState<_HeroInfo> createState() => _HeroInfoState();
}

/// State for [_HeroInfo] handling hover feedback on the CTA button.
class _HeroInfoState extends ConsumerState<_HeroInfo> {

  /// Tracks hover state for the arrow CTA (mainly relevant on desktop).
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final deviceType = ref.watch(deviceProvider);
    final isMobile = deviceType == DeviceType.mobile;
    final Color metaColor = AppPalette.grey500;

    return Padding(
      padding: isMobile
          ? const EdgeInsets.fromLTRB(30, 10, 24, 10)
          : const EdgeInsets.symmetric(vertical: 30, horizontal: 30),
      child: SizedBox.expand(
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment:
                  isMobile ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                Text(
                  'Neu entdecken',
                  textAlign: isMobile ? TextAlign.left : TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 26,
                        color: AppPalette.black,
                      ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: isMobile ? const EdgeInsets.only(right: 60) : EdgeInsets.zero,
                  child: Text(
                    widget.recipe.name,
                    textAlign: isMobile ? TextAlign.left : TextAlign.center,
                    maxLines: isMobile ? 4 : 8,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppPalette.primary,
                          height: 1.05,
                        ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment:
                      isMobile ? MainAxisAlignment.start : MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.access_time, size: 18, color: metaColor),
                    const SizedBox(width: 6),
                    Text(
                      TimeFormatter.formatCookingTime(
                        widget.recipe.cookHours,
                        widget.recipe.cookMinutes,
                      ),
                      style: TextStyle(color: metaColor),
                    ),
                    const SizedBox(width: 16),
                    Container(width: 1, height: 18, color: metaColor),
                    const SizedBox(width: 16),
                    ChallengeLevelIcon(
                      level: widget.recipe.challenge,
                      width: 30,
                      height: 15,
                      fallbackFontSize: 12,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      ChallengeLevelIcon(level: widget.recipe.challenge)
                          .challengeLevelLabel(widget.recipe.challenge),
                      style: TextStyle(color: metaColor),
                    ),
                  ],
                ),
              ],
            ),

            /// ARROW BUTTON с hover
            Positioned(
              right: 0,
              bottom: 0,
              child: MouseRegion(
                onEnter: (_) => setState(() => _isHovering = true),
                onExit: (_) => setState(() => _isHovering = false),
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: widget.onOpen,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isMobile ? 36 : 48,
                    height: isMobile ? 36 : 48,
                    decoration: BoxDecoration(
                      color: _isHovering ? AppPalette.primary : AppPalette.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: _isHovering
                          ? [
                              BoxShadow(
                                color: AppPalette.grey400,
                                offset: const Offset(0, 4),
                                blurRadius: 6,
                              ),
                            ]
                          : [],
                    ),
                    child: Icon(
                      Icons.arrow_forward,
                      color: _isHovering ? AppPalette.white : AppPalette.black,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}






