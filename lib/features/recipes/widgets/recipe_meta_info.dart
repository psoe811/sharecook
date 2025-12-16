import 'package:flutter/material.dart';
import '../../../models/recipe.dart';
import '../../../shared/enums/challenge_level.dart';

class RecipeMetaInfo extends StatelessWidget {
  final Recipe recipe;

  const RecipeMetaInfo({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    const timeIconUrl =
        "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Union.png"; 

    final difficultyIconUrl = _difficultyIconFor(recipe.challenge);
    final servingsText = "${recipe.serves} Personen";
    final timeText = _formatTime(recipe.cookHours, recipe.cookMinutes);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // time
          _MetaItem(
            iconUrl: timeIconUrl,
            label: timeText,
          ),
          const SizedBox(width: 20),

          // Difficulty level
          _MetaItem(
            iconUrl: difficultyIconUrl,
            label: recipe.challenge.displayName,
          ),
          const SizedBox(width: 35),

          // servings
          _MetaItemNoIcon(
            title: "Portionen",
            value: servingsText,
          ),
        ],
      ),
    );
  }

   static String _formatTime(int hours, int minutes) {
    if (hours > 0 && minutes > 0) {
      return "$hours Std $minutes Min";
    } else if (hours > 0) {
      return "$hours Std";
    } else {
      return "$minutes Min";
    }
  }

  static String _difficultyIconFor(ChallengeLevel level) {
    switch (level) {
      case ChallengeLevel.easy:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_1.png";
      case ChallengeLevel.medium:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_2.png";
      case ChallengeLevel.hard:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_3.png";
    }
  }
}

class _MetaItem extends StatelessWidget {
  final String iconUrl;
  final String label;

  const _MetaItem({
    required this.iconUrl,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100, 
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,  
            height: 24, 
            alignment: Alignment.center,
            child: Image.network(
              iconUrl,
              width: 40,  
              height: 20,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Container(
                width: 20,
                height: 15,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.broken_image, size: 18),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MetaItemNoIcon extends StatelessWidget {
  final String title;
  final String value;

  const _MetaItemNoIcon({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80, 
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 24,
            alignment: Alignment.center,
            child: Text(
              title, 
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
