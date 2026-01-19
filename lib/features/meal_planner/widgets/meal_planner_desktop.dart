import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart'; 
import '../../../shared/widgets/page_header.dart';
import '../widgets/week_header.dart';
import 'days_kanban_row.dart';


class MealPlannerDesktop extends ConsumerWidget {
  const MealPlannerDesktop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:  [
        const PageHeader(title: 'Wochenplaner'),
        const WeekHeader(),
        const SizedBox(height: 16),
        const DaysKanbanRow(),

        _buildDragHint(isDarkTheme),
      ],
    );
  }
  Widget _buildDragHint(bool isDarkTheme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: isDarkTheme 
            ? AppPalette.greyWithAlpha(800, 0.3)
            : AppPalette.grey100Alpha03,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDarkTheme ? AppPalette.grey700 : AppPalette.grey200,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.info_outline,
            size: 18,
            color: isDarkTheme ? AppPalette.grey400 : AppPalette.grey600,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              "Rezept verschieben: Karte gedrückt halten und auf gewünschten Tag ziehen",
              style: TextStyle(
                fontSize: 14,
                color: isDarkTheme ? AppPalette.grey300 : AppPalette.grey700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


