import 'package:flutter/material.dart';
import '../../models/recipe.dart';
import '../enums/challenge_level.dart';
import 'time_formatter.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onOpen;

  // optional actions
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  // selection (for FavoritesPage)
  final bool selectable;
  final bool selected;
  final VoidCallback? onSelectToggle;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onOpen,
    this.onEdit,
    this.onDelete,
    this.selectable = false,
    this.selected = false,
    this.onSelectToggle,
  });

  @override
  Widget build(BuildContext context) {
    final image = recipe.imageUrls.isNotEmpty
        ? recipe.imageUrls.first
        : 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/placeholder_recipe.jpg';

    return Stack(
      children: [
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFECE9E6).withValues(alpha: 0.3),
                    const Color(0xFFffffff).withValues(alpha: 0.9),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImage(image),
                      const SizedBox(height: 12),
                      _buildTitle(context),
                      SizedBox(height: 4),
                    ],
                  ),
                  _buildMeta(),
                ],
              ),
            ),
          ),
        ),

        // Checkbox (только если selectable)
        if (selectable)
          Positioned(
            top: 8,
            left: 8,
            child: Checkbox(
              value: selected,
              onChanged: (_) => onSelectToggle?.call(),
            ),
          ),
      ],
    );
  }

  Widget _buildImage(String image) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(
            aspectRatio: 14 / 9,
            child: Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: Colors.grey[200],
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restaurant, size: 40, color: Colors.grey),
                      SizedBox(height: 4),
                      Text('Kein Bild', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Popup menu
        Positioned(
          top: 5,
          right: 5,
          child: _buildPopupMenu(),
        ),
      ],
    );
  }

  Widget _buildPopupMenu() {
    if (onEdit == null && onDelete == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: 28, 
      height: 28,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        shape: BoxShape.circle,
      ),
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        iconSize: 20,
        icon: const Icon(Icons.more_vert),
        onSelected: (v) {
          if (v == 'edit') onEdit?.call();
          if (v == 'delete') onDelete?.call();
        },
        itemBuilder: (_) => [
          if (onEdit != null)
            const PopupMenuItem(
              value: 'edit',
              child: Text('Bearbeiten'),
            ),
          if (onDelete != null)
            const PopupMenuItem(
              value: 'delete',
              child: Text('Löschen'),
            ),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final fontSize = width > 460 ? 16.0 : 12.0;
    
    return SizedBox(
      child: Text(
        recipe.name,
        textAlign: TextAlign.left,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: fontSize,
          height: 1.3,
        ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildMeta() {
    return Row(
      children: [
        Icon(Icons.schedule, size: 14, color: Colors.grey[700]),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            TimeFormatter.formatCookingTime(recipe.cookHours, recipe.cookMinutes),
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
        ),
        Icon(Icons.people, size: 14, color: Colors.grey[700]),
        const SizedBox(width: 4),
        Text(
          '${recipe.serves}',
          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
        ),
        const SizedBox(width: 8),
        Image.network(
          _getDifficultyIcon(recipe.challenge),
          width: 30,
          height: 15,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              _getShortDifficulty(recipe.challenge),
              style: const TextStyle(fontSize: 10, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  String _getDifficultyIcon(ChallengeLevel difficulty) {
    switch (difficulty) {
      case ChallengeLevel.easy:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_1.png";
      case ChallengeLevel.medium:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_2.png";
      case ChallengeLevel.hard:
        return "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_3.png";
    }
  }

  String _getShortDifficulty(ChallengeLevel difficulty) {
    switch (difficulty) {
      case ChallengeLevel.easy:
        return 'Einfach';
      case ChallengeLevel.medium:
        return 'Mittel';
      case ChallengeLevel.hard:
        return 'Schwer';
    }
  }
}