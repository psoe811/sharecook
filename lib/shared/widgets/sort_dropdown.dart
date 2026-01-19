import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

class SortDropdown extends StatelessWidget {
  final String? value;
  final bool isDesktop;
  final ValueChanged<String?> onChanged;

  const SortDropdown({
    super.key,
    required this.value,
    required this.isDesktop,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark; 
    return DropdownButton<String>(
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
      onChanged: onChanged,
      dropdownColor: isDarkTheme ? AppPalette.grey870: const Color.fromARGB(255, 248, 243, 243),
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
        DropdownMenuItem(value: 'newest', child: Text('Neueste')),
        DropdownMenuItem(value: 'name_asc', child: Text('Name ↑')),
        DropdownMenuItem(value: 'name_desc', child: Text('Name ↓')),
        DropdownMenuItem(value: 'difficulty', child: Text('Schwierigkeit')),
        DropdownMenuItem(value: 'time_asc', child: Text('Kochzeit ↑')), 
        DropdownMenuItem(value: 'time_desc', child: Text('Kochzeit ↓')),
        DropdownMenuItem(value: 'rating_desc', child: Text('Bewertung ↓')),
        DropdownMenuItem(value: 'rating_asc', child: Text('Bewertung ↑')), 
      ],
    );
  }
}
