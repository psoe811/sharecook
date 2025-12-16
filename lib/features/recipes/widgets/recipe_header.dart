import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/recipe.dart';
import '../../../shared/widgets/rating_stars.dart';
import '../widgets/recipe_share_service.dart';
import 'package:intl/intl.dart';

class RecipeHeader extends ConsumerWidget {
  final Recipe recipe; 
  final int commentsCount; 

  const RecipeHeader({super.key, 
  required this.recipe, 
  required this.commentsCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatarAsync = ref.watch(authorAvatarProvider(recipe.authorId));
    final authorURL = _getAuthorAvatarURL(recipe.authorId);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  recipe.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.calendar_month),
                  ),
                  IconButton(
                    icon: const Icon(Icons.ios_share),
                    onPressed: () {
                      RecipeShareService.shareRecipe(context: context, recipe: recipe);
                    },
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.bookmark),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              avatarAsync.when(
                loading: () => const CircleAvatar(
                  radius: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (_, __) => const CircleAvatar(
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
                padding: const EdgeInsets.all(8.0), // denke noch  EdgeInsets.symmetric(horizontal: 16)
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                     Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('dd.MM.yyyy').format(recipe.createdAt),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 15),

              // Comments
              Row(
                children: [
                   Icon(Icons.comment, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    commentsCount.toString(),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(width: 18),

              AppRating(
                rating: recipe.rating,
                size: 18,
                readOnly: true,
              ),

            ],
          ),
          if (recipe.authorComment != null && recipe.authorComment!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                recipe.authorComment!,
                style: const TextStyle(fontSize: 14),
              ),
            ),
        ],
       
      ),
      
    );
  }

  Future<String?> _getAuthorAvatarURL(String id) async {
    final res = await Supabase.instance.client.from('recipe_comments').select('author_avatar_url').eq('author_id', id).limit(1);
    if (res.isNotEmpty) {
      return res.elementAt(0).values.first;
    }
    return null;
  }

}

final authorAvatarProvider = FutureProvider.family<String?, String>((ref, authorId) async {
  final res = await Supabase.instance.client
      .from('recipe_comments')
      .select('author_avatar_url')
      .eq('author_id', authorId)
      .limit(1);

  if (res.isEmpty) return null;
  return res.first['author_avatar_url'] as String?;
});




