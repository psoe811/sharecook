import 'package:flutter/material.dart';
import '../../../models/meal_planner_entry.dart';
import '../../../shared/widgets/time_formatter.dart';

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

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                // const Color(0xFFECE9E6).withValues(alpha: 0.3),
                 const Color.fromARGB(255, 250, 238, 127).withValues(alpha: 0.2),
                // const Color(0xFF7BC6CC).withValues(alpha: 0.1),
                const Color(0xFFffffff).withValues(alpha: 0.9),
              ]
            ),
            // Impression effect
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
              // Content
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
                      ),
                      
                      softWrap: true,
                      
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          timeText,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color.fromARGB(255, 110, 108, 108),
                          ),
                        ),
                      ],
                    ),

                  ],
                ),
              ),

              // Actions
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
