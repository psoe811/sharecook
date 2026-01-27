import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import 'package:sharecook/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/recipe.dart';
import '../../../shared/widgets/rating_stars.dart';
import '../widgets/recipe_share_service.dart';
import 'package:intl/intl.dart';
import '../../favorites/services/favorites_service.dart';
import '../../meal_planner/widgets/add_to_meal_planner_dialog.dart';
import '../../meal_planner/state/meal_planner_recipes_provider.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

/// A comprehensive header widget for recipe detail pages.
///
/// Displays essential recipe information and provides interactive controls:
/// - Recipe title with back navigation
/// - Author information and avatar
/// - Creation date and comment count
/// - Recipe rating display
/// - Interactive actions (favorites, sharing, meal planning)
/// - Author comment (if provided)
///
/// The widget is responsive and adapts its layout based on device type.
/// It handles authentication requirements for user-specific actions.
///
/// Example usage:
/// ```dart
/// RecipeHeader(
///   recipe: recipe,
///   commentsCount: 42,
/// )
/// ```
class RecipeHeader extends ConsumerStatefulWidget {
  /// The recipe object containing all recipe data to display.
  ///
  /// Must not be null. Contains information like name, author, rating,
  /// creation date, and author comment.
  final Recipe recipe; 

  /// The number of root-level comments for this recipe.
  ///
  /// Used to display the comment count next to the comment icon.
  /// Typically filtered to count only parent comments (not replies).
  final int commentsCount; 

  /// Creates a [RecipeHeader] widget.
  ///
  /// Both [recipe] and [commentsCount] are required parameters.
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeHeader({
  super.key, 
  required this.recipe, 
  required this.commentsCount,
  });

   @override
  ConsumerState<RecipeHeader> createState() => _RecipeHeaderState();
}

/// The state class for [RecipeHeader].
///
/// Manages:
/// - Favorite status loading and toggling
/// - Authentication checks for protected actions
/// - Avatar fetching for recipe author
/// - Responsive layout based on device type
class _RecipeHeaderState extends ConsumerState<RecipeHeader> {
  /// Service for managing favorite recipes.
  ///
  /// Handles adding/removing recipes from user's favorites list.
  final FavoritesService _favoritesService = FavoritesService();

  /// Whether the current recipe is in the user's favorites.
  ///
  /// `true` if the recipe is favorited by the current user.
  /// `false` if not favorited or user is not logged in.
  bool isFavorite = false;

  /// Loading state for favorite status.
  ///
  /// When `true`, indicates favorite status is being checked or updated.
  /// When `false`, favorite status is known and can be displayed.
  bool loadingFavorite = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteState();
  }

  /// Loads the favorite status of the current recipe for the authenticated user.
  ///
  /// Checks if the recipe is in the user's favorites list.
  /// If no user is logged in, sets [loadingFavorite] to false.
  /// Updates [isFavorite] and [loadingFavorite] state variables.
  Future<void> _loadFavoriteState() async {
    final userId = ref.read(authProvider).value?.userId;
    if (userId == null) {
      setState(() => loadingFavorite = false);
      return;
    }

    final result = await _favoritesService.isFavorite(
      userId: userId,
      recipeId: widget.recipe.id,
    );

    if (!mounted) return;
    setState(() {
      isFavorite = result;
      loadingFavorite = false;
    });
  }

  /// Ensures the user is logged in before performing protected actions.
  ///
  /// If the user is not logged in, shows a dialog prompting them to:
  /// 1. Cancel the action
  /// 2. Create an account
  /// 3. Log in to existing account
  ///
  /// Returns `true` if the user is already logged in.
  /// Returns `false` if the user cancels or needs to authenticate.
  Future<bool> _ensureLoggedIn() async {
    final userId = ref.read(authProvider).value?.userId;

    if (userId == null) {
      final String? action = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Anmeldung erforderlich'),
          content: const Text(
            'Melden Sie sich an oder erstellen Sie ein Konto, um diese Funktion zu nutzen.   ',
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,      
                runSpacing: 8,   
                children: [
                  SizedBox(
                    width: 140,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, 'cancel'),
                      child: const Text(
                        'Abbrechen',
                        style: TextStyle(color: AppPalette.grey400),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, 'register'),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppPalette.primary),
                        foregroundColor: AppPalette.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text('Konto erstellen'),
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, 'login'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppPalette.primary,
                        foregroundColor: AppPalette.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text('Einloggen'),
                    ),
                  ),
                  
                  
                ],
              ),
            ),
          ],
        ),
      );

      if (!mounted) return false;

      if (action == 'login') {
        Navigator.pushNamed(context, '/login');
      } else if (action == 'register') {
        Navigator.pushNamed(context, '/register');
      }

      return false;
    }

    return true;
  }

  /// Toggles the favorite status of the current recipe.
  ///
  /// Requires user authentication. If not authenticated, shows login dialog.
  /// Adds to favorites if not currently favorited, removes if already favorited.
  /// Updates [isFavorite] state and shows loading indicator during operation.
  /// Displays error snackbar if the operation fails.
  Future<void> _toggleFavorite() async {
    if (!(await _ensureLoggedIn())) return;
    
    final userId = ref.read(authProvider).value!.userId!;

    setState(() => loadingFavorite = true);

    try {
      if (isFavorite) {
        await _favoritesService.removeFromFavorites(
          userId,
          widget.recipe.id,
        );
      } else {
        await _favoritesService.addToFavorites(
          userId: userId,
          recipeId: widget.recipe.id,
        );
      }

      if (!mounted) return;
      setState(() => isFavorite = !isFavorite);
    } catch (e) {
      debugPrint('Favorite error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fehler beim Speichern')),
      );
    } finally {
      if (mounted) setState(() => loadingFavorite = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch for author avatar URL
    final avatarAsync =
    ref.watch(authorAvatarProvider(widget.recipe.authorId));

     // Determine device type for responsive layout 
    final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row with back button, title, and action icons
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Back button
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: Icon(
                    Icons.keyboard_backspace,
                    size: isDesktop ? 32 : 28,
                    color: AppPalette.grey400,
                  ),
                ),
              ),
              
              SizedBox(width: isDesktop ? 16 : 12),
              
              // recipe title
              Expanded(
                child: Text(
                  widget.recipe.name,
                  style:  TextStyle(
                    fontSize: isDesktop ? 28 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(width: isDesktop ? 16 : 12),

              // Action icons
              Row(
                children: [
                  // Add to meal planner icon
                  IconButton(
                    icon: const Icon(Icons.calendar_month),
                    onPressed: ()  {
                      () async {
                        if (!(await _ensureLoggedIn())) return;
                        if (!context.mounted) return;
                        final selectedDate = await showDialog<DateTime>(
                          context: context,
                          builder: (_) => const AddToMealPlannerDialog(),
                        );
                        if (!context.mounted) return;

                        if (selectedDate == null) return;
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          await ref
                              .read(mealPlannerRecipesProvider.notifier)
                              .addEntry(
                                recipeId: widget.recipe.id,
                                date: selectedDate,
                              );

                          if (!mounted) return;
                          
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Zum Wochenplaner hinzugefügt'),
                              backgroundColor: AppPalette.success, 
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Dieses Rezept ist bereits an diesem Tag vorhanden',
                              ),
                            ),
                          );
                        }
                      }(); 
                    },
                  ),

                  // Share icon
                  IconButton(
                    icon: const Icon(Icons.ios_share),
                    onPressed: () {
                      RecipeShareService.shareRecipe(context: context, recipe: widget.recipe);
                    },
                  ),

                  // Favorite icon
                  IconButton(
                    onPressed: loadingFavorite ? null : (){    _toggleFavorite();
                    },
                    icon: Icon(
                      isFavorite ? Icons.bookmark : Icons.bookmark_border,
                      color: isFavorite ? AppPalette.primary : null,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Meta information row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Author avatar
              avatarAsync.when(
                loading: () => const CircleAvatar(
                  radius: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (err, stack) => const CircleAvatar(
                  radius: 20,
                  child: Icon(Icons.error),
                ),
                data: (url) => CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(
                    url ??
                    'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/default-avatar.jpg',
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Creation date
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today, size: 16),
                    SizedBox(width: 6),
                    Text(
                      DateFormat('dd.MM.yyyy').format(widget.recipe.createdAt),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 15),

              // Comment count
              Row(
                children: [
                  Icon(Icons.comment, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    widget.commentsCount.toString(),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(width: 18),

              // Rating stars
              AppRating(
                rating: widget.recipe.rating,
                size: 18,
                readOnly: true,
              ),
            ],
          ),
          
          // autor comment
          if (widget.recipe.authorComment != null && widget.recipe.authorComment!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                widget.recipe.authorComment!,
                style: const TextStyle(fontSize: 14),
              ),
            ),
        ],
      ),
    );
  }
}

/// A Riverpod provider that fetches the avatar URL for a given user ID.
///
/// This provider queries the Supabase `profiles` table to retrieve
/// the `avatar_url` for the specified user.
///
/// - Family parameter: The user ID to fetch avatar for
/// - Returns: The avatar URL as a String, or `null` if not found
///
/// Example usage:
/// ```dart
/// final avatar = ref.watch(authorAvatarProvider(userId));
/// ```
final authorAvatarProvider = FutureProvider.family<String?, String>((ref, authorId) async {
  final res = await Supabase.instance.client
      .from('profiles')
      .select('avatar_url')
      .eq('id', authorId)
      .maybeSingle(); 

  return res?['avatar_url'] as String?;
});

