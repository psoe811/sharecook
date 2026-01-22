import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../features/recipes/state/recipe_filter_state.dart';

class SortDropdown extends StatelessWidget {
  final RecipeSort value;
  final bool isDesktop;
  final ValueChanged<RecipeSort> onChanged;

  const SortDropdown({
    super.key,
    required this.value,
    required this.isDesktop,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark; 
    return DropdownButton<RecipeSort>(
      value: value,
      hint: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 30 : 10,
        ),
        child: Text(
          'Sortieren',
          style: TextStyle(
            fontSize: isDesktop ? 16 : 14,
            color: isDarkTheme ? AppPalette.grey50: AppPalette.grey600,
          ),
        ),
      ),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      dropdownColor: isDarkTheme ? AppPalette.grey870: AppPalette.white01,
      borderRadius: BorderRadius.circular(12),
      elevation: 8,
      menuMaxHeight: 300,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 0 : 5,
      ),
      style: TextStyle(
        fontSize: isDesktop ? 16 : 14,
        color: isDarkTheme? AppPalette.grey25: AppPalette.black,
      ),
      items: const [
        DropdownMenuItem(value: RecipeSort.fastest, child: Text('Schnellste')),
        DropdownMenuItem(value: RecipeSort.newest, child: Text('Neueste')),
        DropdownMenuItem(value: RecipeSort.nameAsc, child: Text('Name ↑')),
        DropdownMenuItem(value: RecipeSort.nameDesc, child: Text('Name ↓')),
        DropdownMenuItem(value: RecipeSort.difficultyAsc, child: Text('Schwierigkeit ↑')),
        DropdownMenuItem(value: RecipeSort.difficultyDesc, child: Text('Schwierigkeit ↓')),
        DropdownMenuItem(value: RecipeSort.timeAsc, child: Text('Kochzeit ↑')), 
        DropdownMenuItem(value: RecipeSort.timeDesc, child: Text('Kochzeit ↓')),
        DropdownMenuItem(value: RecipeSort.ratingAsc, child: Text('Bewertung ↑')),
        DropdownMenuItem(value: RecipeSort.ratingDesc, child: Text('Bewertung ↓')), 
      ],
    );
  }
}
