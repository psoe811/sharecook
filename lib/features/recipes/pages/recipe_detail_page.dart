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
  List<Comment> allComments = [];
  int rootCommentsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    final comments = await CommentService().getRecipeComments(widget.recipeId);
    if (!mounted) return;
    setState(() {
      allComments = comments;
      rootCommentsCount = allComments.where((c) => c.parentId == null).length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipeAsync = ref.watch(recipeProvider(widget.recipeId));
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    
    final nav = ResponsiveNav.build(
      context, ref,
      isDarkTheme 
        ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
        : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    return recipeAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Fehler: $err'))),
      data: (recipe) {
        if (recipe == null) {
          return const Scaffold(body: Center(child: Text('Rezept nicht gefunden')));
        }

        return Scaffold(
          appBar: nav.isDesktop ? null : (nav.widget as PreferredSizeWidget),
          drawer: nav.isDesktop ? null : const MobileDrawer(),
          body: SingleChildScrollView(
            child: Column(
              children: [
                if (nav.isDesktop) nav.widget,
                _buildMainContent(context, nav.isDesktop, recipe),
                const SizedBox(height: 60),
                const ResponsiveFooter(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainContent(BuildContext context, bool isDesktop, Recipe recipe) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 20),
      child: Column(
        children: [
          RecipeHeader(recipe: recipe, commentsCount: rootCommentsCount),
          const SizedBox(height: 10),
          RecipeImagesCarousel(images: recipe.imageUrls),
          const SizedBox(height: 30),
          isDesktop ? _buildDesktopLayout(recipe) : _buildMobileLayout(recipe),
          const SizedBox(height: 30),
          _buildCommentsSection(recipe),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(Recipe recipe) {
    return Row(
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
            children: [
              RecipeNutritionTable(recipe: recipe),
              const SizedBox(height: 30),
              const RecipeRecommended(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(Recipe recipe) {
    return Column(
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
        const RecipeRecommended(),
      ],
    );
  }

  Widget _buildCommentsSection(Recipe recipe) {
    final authAsync = ref.watch(authProvider);
    return authAsync.when(
      data: (authState) => RecipeComments(
        recipeId: recipe.id,
        currentUser: AppUser(
          id: authState.userId ?? '',
          name: authState.username ?? 'Guest',
          email: authState.email ?? '',
          avatarUrl: authState.pictureURL ?? '',
          role: authState.role,
        ),
        initialComments: allComments,
        onCommentsUpdated: (updatedComments) {
          setState(() {
            allComments = updatedComments;
            rootCommentsCount = allComments.where((c) => c.parentId == null).length;
          });
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Text('Comments Error: $err'),
    );
  }
}
