import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../widgets/recipe_header.dart';
import '../services/recipe_service.dart';
import '../../../models/recipe.dart';
import '../../../models/user.dart';
import '../../../models/comment.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../widgets/recipe_images_carousel.dart';
import '../widgets/recipe_meta_info.dart';
import '../widgets/recipe_servings_ingredients.dart';
import '../widgets/recipe_steps.dart';
import '../widgets/recipe_nutrition_table.dart';
import '../widgets/recipe_recommended.dart';
import '../widgets/recipe_comments.dart';

import '../services/comment_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';


class RecipeDetailPage extends ConsumerStatefulWidget {
  final String recipeId;


  const RecipeDetailPage({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends ConsumerState<RecipeDetailPage> {
  late Future<Recipe?> futureRecipe;
  List<Comment> allComments = [];
  int rootCommentsCount = 0;
  Recipe? recipe;

  @override
  void initState() {
    super.initState();
    futureRecipe = RecipeService().getRecipeById(widget.recipeId).then((r) {
      recipe = r;
      return r;
    });

    // Upload comments
    _loadComments();
  }

  Future<void> _loadComments() async {
    final comments = await CommentService().getRecipeComments(widget.recipeId);
    setState(() {
      allComments = comments;
      rootCommentsCount = allComments.where((c) => c.parentId == null).length;
    });
  }

  @override
  Widget build(BuildContext context) {
     final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final authAsync = ref.watch(authProvider);

    if (recipe == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    Widget commentsWidget = authAsync.when(
      data: (authState) {
        final currentUser = AppUser(
          id: authState.userId ?? '',
          name: authState.username ?? 'Guest',
          email: authState.email ?? '',
          avatarUrl: authState.pictureURL ?? '',
          role: authState.role,
        );

        return RecipeComments(
          recipeId: recipe!.id,
          currentUser: currentUser,
          initialComments: allComments,
          onCommentsUpdated: (updatedComments) {
            setState(() {
              allComments = updatedComments;
              rootCommentsCount =
                  allComments.where((c) => c.parentId == null).length;
            });
          },
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );


    // DESKTOP
    if (nav.isDesktop) {
      return Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              nav.widget,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 100),
                child: RecipeHeader(
                  recipe: recipe!,
                  commentsCount: rootCommentsCount,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 100,
                ),
                child: Column(
                  children: [
                    RecipeImagesCarousel(images: recipe!.imageUrls),
                    const SizedBox(height: 30),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 65,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RecipeMetaInfo(recipe: recipe!),
                              const SizedBox(height: 30),
                              RecipeServingsIngredients(recipe: recipe!),
                              const SizedBox(height: 30),
                              RecipeSteps(recipe: recipe!),
                            ],
                          ),
                        ),
                        const SizedBox(width: 40),
                        Expanded(
                          flex: 35,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RecipeNutritionTable(recipe: recipe!),
                              const SizedBox(height: 30),
                              RecipeRecommended(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    commentsWidget,
                  ],
                ),
              ),
              const SizedBox(height: 60),
              const ResponsiveFooter(),
            ],
          ),
        ),
      );
    }

    // MOBILE
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: RecipeHeader(
                  recipe: recipe!, commentsCount: rootCommentsCount),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: RecipeImagesCarousel(images: recipe!.imageUrls),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RecipeMetaInfo(recipe: recipe!),
                  const SizedBox(height: 20),
                  RecipeServingsIngredients(recipe: recipe!),
                  const SizedBox(height: 20),
                  RecipeSteps(recipe: recipe!),
                  const SizedBox(height: 20),
                  RecipeNutritionTable(recipe: recipe!),
                  const SizedBox(height: 20),
                  RecipeRecommended(),
                  const SizedBox(height: 20),
                  commentsWidget,
                ],
              ),
            ),
            const SizedBox(height: 60),
            const ResponsiveFooter(),
          ],
        ),
      ),
    );
  }
}
