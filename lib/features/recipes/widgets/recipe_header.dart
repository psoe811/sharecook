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


class RecipeHeader extends ConsumerStatefulWidget {
  final Recipe recipe; 
  final int commentsCount; 

  const RecipeHeader({
  super.key, 
  required this.recipe, 
  required this.commentsCount,
  });

   @override
  ConsumerState<RecipeHeader> createState() => _RecipeHeaderState();
}

class _RecipeHeaderState extends ConsumerState<RecipeHeader> {
  final FavoritesService _favoritesService = FavoritesService();

  bool isFavorite = false;
  bool loadingFavorite = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteState();
  }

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
    final avatarAsync =
    ref.watch(authorAvatarProvider(widget.recipe.authorId));
     final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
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

              // icons
              Row(
                children: [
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

                  IconButton(
                    icon: const Icon(Icons.ios_share),
                    onPressed: () {
                      RecipeShareService.shareRecipe(context: context, recipe: widget.recipe);
                    },
                  ),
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

          // meta info
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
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

              // Comments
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

final authorAvatarProvider = FutureProvider.family<String?, String>((ref, authorId) async {
  final res = await Supabase.instance.client
      .from('profiles')
      .select('avatar_url')
      .eq('id', authorId)
      .maybeSingle(); 

  return res?['avatar_url'] as String?;
});

