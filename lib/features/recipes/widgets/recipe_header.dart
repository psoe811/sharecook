import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../models/recipe.dart';
import '../../../shared/constants.dart';
import '../widgets/recipe_share_service.dart';

class RecipeHeader extends StatelessWidget {
  final Recipe recipe;  

  const RecipeHeader({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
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
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(
                  'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/default-avatar.jpg',
                ),
              ),
              const SizedBox(width: 8),

              Padding(
                padding: const EdgeInsets.all(8.0), // denke noch  EdgeInsets.symmetric(horizontal: 16)
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      "${recipe.createdAt.day}.${recipe.createdAt.month}.${recipe.createdAt.year}",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              //const SizedBox(width: 12),

              // Comments
              Row(
                children: [
                  const Icon(Icons.comment, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    recipe.comments.length.toString(),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Raiting
              RatingBar.builder(
                initialRating: recipe.rating,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemSize: 18,
                itemPadding: const EdgeInsets.symmetric(horizontal: 1.0),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: primaryOrange,
                ),
                onRatingUpdate: (_) {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

