import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../shared/date_formatters.dart';
import '../../../models/meal_planner_entry.dart';
import '../../../models/drag_meal_entry.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';
import 'recipe_card.dart';

/// A column representing a single day in the meal planner.
///
/// Displays meal planner entries for a specific date with support for:
/// - Drag-and-drop between days (desktop: drag)
/// - Visual highlighting for today and weekends
/// - Entry deletion with confirmation dialog
/// - Add recipe button navigation
/// - Empty state when no recipes are planned
///
/// Used in the weekly meal planner view to show planned meals for each day.
class DayColumn extends ConsumerWidget {
  final DateTime date;
  final List<MealPlannerEntry> entries;
  final void Function(String entryId)? onDelete;
  final void Function(String entryId, DateTime newDate)? onMove;

  const DayColumn({
    super.key,
    required this.date,
    required this.entries,
    this.onDelete,
    this.onMove,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;

    /// Checks if two DateTime objects represent the same calendar day.
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    // Filter entries for this specific day
    final dayEntries = entries.where((e) => sameDay(e.date, date)).toList();

    /// Creates a draggable widget with platform-appropriate behavior.
    ///
    /// Desktop: Standard drag with visual feedback
    Widget buildDraggable({
      required Widget child,
      required DragMealEntry data,
    }) {
      if (isDesktop) {
        return Draggable<DragMealEntry>(
          data: data,
          feedback: Material(
            color: Colors.transparent,
            child: SizedBox(width: 150, child: child),
          ),
          childWhenDragging: Opacity(opacity: 0.4, child: child),
          child: child,
        );
      }

      return LongPressDraggable<DragMealEntry>(
        data: data,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(width: 260, child: child),
        ),
        childWhenDragging: Opacity(opacity: 0.4, child: child),
        child: child,
      );
    }

    return DragTarget<DragMealEntry>(
      onWillAcceptWithDetails: (details) {
        // Prevent dropping an entry on the same day it came from
        return !sameDay(details.data.fromDate, date);
      },
      onAcceptWithDetails: (details) {
        // Move the entry to this day
        onMove?.call(details.data.entryId, date);
      },
      builder: (context, candidateData, rejectedData) {
        final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
        final isHovering = candidateData.isNotEmpty;

        final isWeekend =
          date.weekday == DateTime.saturday ||
          date.weekday == DateTime.sunday;

        final now = DateTime.now();
        final isToday =
            date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
        final headerTextColor = isWeekend
            ? isDarkTheme ?
            AppPalette.primaryDark : AppPalette.primary
            : Theme.of(context).colorScheme.onSurface;

        // Theme-aware colors
        final headerSubTextColor = isDarkTheme ? 
        AppPalette.grey800 :
        Theme.of(context).colorScheme.secondary;
        

        return Container(
          width: 153, 
          decoration: BoxDecoration(
            color: isToday
                ? (isDarkTheme ? AppPalette.hoverBlueSoftDark : AppPalette.hoverBlueLight)
                : (isHovering ? AppPalette.blueLightDark : Theme.of(context).colorScheme.surfaceContainer),
            border: Border.all(
              color: isToday
                  ? AppPalette.hoverBlueOutline
                  : Theme.of(context).colorScheme.outline,
              width: isToday ? 2 : 0.5,
            ),
          ),
          child: Column(
            children: [
              // Header with day name and date
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isToday
                    ? (isDarkTheme ? AppPalette.blueLightDark : AppPalette.hoverBlueSoftDark)
                    : (isDarkTheme ? AppPalette.blueDark : AppPalette.hoverBlueLight),
                  border: Border(
                    bottom: BorderSide(color: Theme.of(context).colorScheme.outline,),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      formatDayLabel(date),
                      style:  TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: headerTextColor,
                      ),
                    ),
                    Text(
                      formatDayDate(date),
                      style:  TextStyle(
                        fontSize: 11,
                        color: headerSubTextColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Content area with recipe entries
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: dayEntries.isEmpty
                      ?  Center(
                          child: Text(
                            'Keine Rezepte',
                            style: TextStyle(color: AppPalette.grey400),
                          ),
                        )
                      : Column(
                          children: dayEntries.map((entry) {
                            final card = RecipeCard(
                              entry: entry,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/recipe-detail',
                                  arguments: entry.recipeId, 
                                );
                              },
                              onDelete: ()  {
                                () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Rezept entfernen'),
                                      content: const Text(
                                        'Möchtest du dieses Rezept wirklich entfernen?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, false),
                                          child: const Text('Abbrechen'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () => Navigator.pop(context, true),
                                          child: const Text('Entfernen'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true) {
                                    onDelete?.call(entry.id);
                                  }
                                }();
                              },
                            );

                            return buildDraggable(
                              data: DragMealEntry(
                                entryId: entry.id,
                                fromDate: entry.date,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: card,
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ),

              // Add recipe button
              Padding(
                padding: const EdgeInsets.all(12),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/recipes');
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                  ),
                  child: const Text(
                    '+ Rezept',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
