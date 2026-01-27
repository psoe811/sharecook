import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/meal_planner_provider.dart';
import '../state/meal_planner_recipes_provider.dart';
import '../week_days.dart';
import 'day_column.dart';

/// Horizontal kanban-style row displaying meal planner entries for a week.
///
/// Shows a scrollable row of [DayColumn] widgets, each representing one day
/// of the current week. Automatically calculates the required height based
/// on the maximum number of recipes planned for any single day.
///
/// Features:
/// - Dynamic height adjustment based on content
/// - Loading and error states for meal planner data
/// - Integration with meal planner state providers
/// - Support for deleting and moving entries between days
/// - Horizontal scrolling for viewing all days of the week
class DaysKanbanRow extends ConsumerWidget {
  const DaysKanbanRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(mealPlannerProvider).week;
    final recipesAsync = ref.watch(mealPlannerRecipesProvider);

    final days = generateWeekDays(week.start);

    return recipesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Text(
          'Fehler: $err',
          style:  TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
      data: (entries) {
        int maxEntriesPerDay = 0;

        /// Checks if two DateTime objects represent the same calendar day.
        bool sameDay(DateTime a, DateTime b) =>
            a.year == b.year && a.month == b.month && a.day == b.day;

        // Calculate the maximum number of entries for any day in the week
        for (final day in days) {
          final count = entries.where((e) => sameDay(e.date, day)).length;
          if (count > maxEntriesPerDay) {
            maxEntriesPerDay = count;
          }
        }

        const int minRows = 1;

        final effectiveRows = maxEntriesPerDay < minRows
            ? minRows
            : maxEntriesPerDay;

        // Calculate table height based on content
        const double headerHeight = 160;
        const double cardHeight = 90; 
        const double verticalPadding = 30;

        final double tableHeight =
          headerHeight +
          (effectiveRows * cardHeight) +
          verticalPadding;

        return SizedBox(
          height: tableHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: DayColumn(
                  date: days[index],
                  entries: entries,
                  onDelete: (entryId) {
                    // Delete an entry from the meal planner
                    ref.read(mealPlannerRecipesProvider.notifier)
                        .deleteEntry(entryId);
                  },
                  onMove: (entryId, newDate) {
                    // Move an entry to a different day
                    () async {
                      try {
                        await ref
                            .read(mealPlannerRecipesProvider.notifier)
                            .moveEntry(
                              entryId: entryId,
                              newDate: newDate,
                            );
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Dieses Rezept gibt es bereits an diesem Tag'),
                            ),
                          );
                        }
                      }
                    }();
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

