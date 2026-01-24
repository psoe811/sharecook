import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/meal_planner_provider.dart';
import '../state/meal_planner_recipes_provider.dart';
import '../week_days.dart';
import 'day_column.dart';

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

        bool sameDay(DateTime a, DateTime b) =>
            a.year == b.year && a.month == b.month && a.day == b.day;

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
                    ref
                        .read(mealPlannerRecipesProvider.notifier)
                        .deleteEntry(entryId);
                  },
                  onMove: (entryId, newDate) {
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

