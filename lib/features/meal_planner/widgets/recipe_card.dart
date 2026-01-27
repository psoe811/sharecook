import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/meal_planner_entry.dart';
import '../../../shared/widgets/time_formatter.dart';
import '../../../core/theme/app_gradients.dart';

/// Compact card widget for displaying recipes in the desktop meal planner.
///
/// Shows a recipe entry with title, cooking time, and delete action.
/// 
/// In desktop layout, recipes are moved via drag & drop,
/// so only delete button is provided. For mobile layout with move button,
/// see the mobile meal planner implementation.
///
/// ## Desktop-specific features
/// - Drag & drop support (handled by parent DayColumn)
/// - Tappable to navigate to recipe details
/// - Cooking time display with icon
/// - Delete button for removing from planner
/// - Gradient background using AppGradients
class RecipeCard extends StatelessWidget {
  final MealPlannerEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const RecipeCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final timeText = TimeFormatter.formatCookingTime(
      entry.cookHours,
      entry.cookMinutes,
    );
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Material(
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
            gradient: AppGradients.cardPlaner(context),
            // Subtle shadow effect
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.5),
                blurRadius: 4,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Content area (title and cooking time)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppPalette.grey950
                      ),
                      
                      softWrap: true,
                      
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                         Icon(Icons.schedule, size: 12, color: isDarkTheme ? AppPalette.grey700 : AppPalette.grey400),
                        const SizedBox(width: 4),
                        Text(
                          timeText,
                          style: TextStyle(
                            fontSize: 10,
                            color: isDarkTheme ? AppPalette.grey700 : AppPalette.grey400),
                        ),
                      ],
                    ),

                  ],
                ),
              ),

              // Delete action button
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                color: Colors.grey,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
