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

/// A detailed view page for displaying individual recipes with comprehensive information.
///
/// This page provides a complete view of a recipe including:
/// - Recipe images in a carousel
/// - Meta information (cooking time, difficulty, etc.)
/// - Ingredients and servings
/// - Step-by-step cooking instructions
/// - Nutritional information
/// - Recommended recipes
/// - Comments and user interactions
///
/// The layout is responsive and adapts to desktop and mobile screen sizes.
/// For desktop, a two-column layout is used with main content on the left and
/// sidebar content on the right. For mobile, a single-column layout is used.
///
/// Example usage:
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(
///     builder: (context) => RecipeDetailPage(recipeId: 'recipe123'),
///   ),
/// );
/// ```
class RecipeDetailPage extends ConsumerStatefulWidget {
  /// The unique identifier of the recipe to display.
  ///
  /// This ID is used to fetch recipe data from the backend service
  /// and must correspond to an existing recipe in the database.
  final String recipeId;

  /// Creates a [RecipeDetailPage] widget.
  ///
  /// The [recipeId] parameter is required and must not be null.
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeDetailPage({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

/// The state class for [RecipeDetailPage].
///
/// Manages the state of the recipe detail page including:
/// - Loading and displaying recipe data
/// - Managing comments for the recipe
/// - Handling responsive layout changes
/// - Managing user authentication state for comments
class _RecipeDetailPageState extends ConsumerState<RecipeDetailPage> {
  /// List of all comments associated with the current recipe.
  ///
  /// This includes both root comments and nested replies.
  /// The list is updated whenever comments are loaded, added, or modified.
  List<Comment> allComments = [];

  /// Count of root-level comments (comments without a parent).
  ///
  /// This is used to display the total number of top-level comments
  /// in the recipe header section.
  int rootCommentsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  /// Loads comments for the current recipe from the comment service.
  ///
  /// This method is called during initialization and updates the
  /// [allComments] and [rootCommentsCount] state variables.
  /// It handles the mounted state to prevent calling [setState]
  /// after the widget has been disposed.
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
     // Watch for recipe data changes using Riverpod provider
    final recipeAsync = ref.watch(recipeProvider(widget.recipeId));
    // Determine if the current theme is dark mode
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    
    // Build responsive navigation based on screen size
    final nav = ResponsiveNav.build(
      context, ref,
      isDarkTheme 
        ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
        : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    return recipeAsync.when(
      // Display loading indicator while recipe data is being fetched
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      // Display error message if recipe data fails to load
      error: (err, stack) => Scaffold(body: Center(child: Text('Fehler: $err'))),
      // Display recipe content when data is successfully loaded
      data: (recipe) {
        if (recipe == null) {
          return const Scaffold(body: Center(child: Text('Rezept nicht gefunden')));
        }

        return Scaffold(
          // Use app bar for mobile, null for desktop (navigation is built differently)
          appBar: nav.isDesktop ? null : (nav.widget as PreferredSizeWidget),
          drawer: nav.isDesktop ? null : const MobileDrawer(),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Display desktop navigation if applicable
                if (nav.isDesktop) nav.widget,
                // Main content area
                _buildMainContent(context, nav.isDesktop, recipe),
                const SizedBox(height: 60),
                // Responsive footer widget
                const ResponsiveFooter(),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Builds the main content section of the recipe detail page.
  ///
  /// This method creates the responsive layout container and delegates
  /// to either [_buildDesktopLayout] or [_buildMobileLayout] based on
  /// the screen size.
  ///
  /// - [context]: The build context
  /// - [isDesktop]: Boolean indicating if the current layout is desktop
  /// - [recipe]: The [Recipe] object containing all recipe data
  ///
  /// Returns a [Widget] containing the main recipe content with appropriate
  /// horizontal padding based on screen size.
  Widget _buildMainContent(BuildContext context, bool isDesktop, Recipe recipe) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 20),
      child: Column(
        children: [
          // Recipe title, description, and comment count
          RecipeHeader(recipe: recipe, commentsCount: rootCommentsCount),
          const SizedBox(height: 10),

          // Image carousel displaying recipe images
          RecipeImagesCarousel(images: recipe.imageUrls),
          const SizedBox(height: 30),

          // Responsive layout based on screen size
          isDesktop ? _buildDesktopLayout(recipe) : _buildMobileLayout(recipe),
          const SizedBox(height: 30),

           // Comments section with user interaction
          _buildCommentsSection(recipe),
        ],
      ),
    );
  }

  /// Builds the desktop-specific layout for recipe content.
  ///
  /// Uses a two-column layout with:
  /// - Left column (65% width): Meta info, ingredients, and steps
  /// - Right column (35% width): Nutrition table and recommended recipes
  ///
  /// - [recipe]: The [Recipe] object containing all recipe data
  ///
  /// Returns a [Widget] representing the desktop layout.
  Widget _buildDesktopLayout(Recipe recipe) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main content column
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

        // Sidebar column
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

  /// Builds the mobile-specific layout for recipe content.
  ///
  /// Uses a single-column layout with all recipe sections stacked vertically.
  /// This layout is used on mobile devices and small screens.
  ///
  /// - [recipe]: The [Recipe] object containing all recipe data
  ///
  /// Returns a [Widget] representing the mobile layout.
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

  /// Builds the comments section with user authentication handling.
  ///
  /// This method watches the authentication provider and displays:
  /// - Loading indicator while checking auth state
  /// - Error message if auth fails
  /// - [RecipeComments] widget with current user data when authenticated
  ///
  /// - [recipe]: The [Recipe] object containing recipe data
  ///
  /// Returns a [Widget] representing the comments section.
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
