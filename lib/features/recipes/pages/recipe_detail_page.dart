import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../widgets/recipe_header.dart';
import '../services/recipe_service.dart';
import '../../../data/models/recipe.dart';
import '../../../data/models/user.dart';
import '../../../data/models/comment.dart';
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

class RecipeDetailPage extends ConsumerStatefulWidget {
  final String recipeId;

  const RecipeDetailPage({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends ConsumerState<RecipeDetailPage> {
  late Future<Recipe?> futureRecipe;
  late Future<List<Comment>> futureComments;

  @override
  void initState() {
    super.initState();
    futureRecipe = RecipeService().getRecipeById(widget.recipeId);
    futureComments = CommentService().getRecipeComments(widget.recipeId);
  }

  @override
  Widget build(BuildContext context) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final authAsync = ref.watch(authProvider);

    return FutureBuilder(
      future: Future.wait([futureRecipe, futureComments]),
      builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
        // LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ERROR
        if (snapshot.hasError || snapshot.data == null || snapshot.data![0] == null) {
          return const Scaffold(
            body: Center(child: Text("Error loading recipe")),
          );
        }

        final recipe = snapshot.data![0] as Recipe;
        final comments = snapshot.data![1] as List<Comment>;

        Widget commentsWidget = authAsync.when(
          data: (authState) {
            // Always create a currentUser, even if the user is not authorized
            final currentUser = authState.isAuthenticated
                ? AppUser(
                    id: authState.userId!,
                    name: authState.username ?? '',
                    email: authState.email ?? '',
                    avatarUrl: '',
                    role: 'user',
                  )
                : AppUser(
                    id: '',
                    name: 'Guest',
                    email: '',
                    avatarUrl: '',
                    role: 'guest',
                  );

            return RecipeComments(
              recipeId: recipe.id,
              currentUser: currentUser,
              initialComments: comments,
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (err, stack) => Text('Error: $err'),
        );


        // DESKTOP
        if (nav.isDesktop) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  nav.widget,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 100),
                    child: RecipeHeader(recipe: recipe),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 100,
                    ),
                    child: Column(
                      children: [
                        RecipeImagesCarousel(images: recipe.imageUrls),
                        const SizedBox(height: 30),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 65,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RecipeMetaInfo(recipe: recipe),
                                  const SizedBox(height: 30),
                                  RecipeServingsIngredients(recipe: recipe),
                                  const SizedBox(height: 30),
                                  RecipeSteps(recipe: recipe),
                                ],
                              ),
                            ),
                            const SizedBox(width: 40),
                            Expanded(
                              flex: 35,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RecipeNutritionTable(recipe: recipe),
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
                ],
              ),
            ),
          );
        }

        // MOBILE
        return Scaffold(
          appBar: nav.widget as PreferredSizeWidget,
          drawer: const MobileDrawer(),
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: RecipeHeader(recipe: recipe),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: RecipeImagesCarousel(images: recipe.imageUrls),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RecipeMetaInfo(recipe: recipe),
                      const SizedBox(height: 20),
                      RecipeServingsIngredients(recipe: recipe),
                      const SizedBox(height: 20),
                      RecipeSteps(recipe: recipe),
                      const SizedBox(height: 20),
                      RecipeNutritionTable(recipe: recipe),
                      const SizedBox(height: 20),
                      RecipeRecommended(),
                      const SizedBox(height: 20),
                      commentsWidget,
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

