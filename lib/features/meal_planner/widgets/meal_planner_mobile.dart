import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/shared/constants.dart';

import '../state/meal_planner_provider.dart';
import '../state/meal_planner_recipes_provider.dart';
import '../week_days.dart';
import '../widgets/week_header.dart';
import '../../../shared/date_formatters.dart';
import '../../../shared/enums/meal_planner_dialog_mode.dart';
import '../../../models/meal_planner_entry.dart';
import 'add_to_meal_planner_dialog.dart';
import '../../../shared/widgets/time_formatter.dart';


class MealPlannerMobile extends ConsumerWidget { 
  const MealPlannerMobile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) { 
    final entriesAsync = ref.watch(mealPlannerRecipesProvider);
    final week = ref.watch(mealPlannerProvider).week;
    final days = generateWeekDays(week.start);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Page title
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Wochenplaner',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        
        // Week navigation
        const WeekHeader(),
        
        // Loading state
        if (entriesAsync.isLoading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (entriesAsync.hasError)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Fehler beim Laden: ${entriesAsync.error}',
              style: const TextStyle(color: Colors.red),
            ),
          )
        else
          // Day accordions
          for (final day in days)
            DayAccordion(date: day),

      ],
    );
  }
}

class DayAccordion extends ConsumerStatefulWidget {
  final DateTime date;

  const DayAccordion({super.key, required this.date});

  @override
  ConsumerState<DayAccordion> createState() =>
      _DayAccordionState();
}

class _DayAccordionState
    extends ConsumerState<DayAccordion> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final entriesAsync =
        ref.watch(mealPlannerRecipesProvider);
    final entries = entriesAsync.value ?? [];

    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;

    final dayEntries = entries
        .where((e) => sameDay(e.date, widget.date))
        .toList();

    final isWeekend =
        widget.date.weekday == DateTime.saturday ||
        widget.date.weekday == DateTime.sunday;

    final now = DateTime.now();
    final isToday =
        widget.date.year == now.year &&
        widget.date.month == now.month &&
        widget.date.day == now.day;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        decoration: BoxDecoration(
          color: isToday
              ? Color.fromARGB(255, 239, 248, 255)
              : (_expanded
                  ? Colors.white
                  : Colors.grey.shade50),
          border: Border.all(
            color: isToday
                ? Colors.blue.shade400
                : Colors.grey.shade300,
            width: isToday ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(0),
        ),
        child: ExpansionTile(
          onExpansionChanged: (value) {
            setState(() => _expanded = value);
          },

          tilePadding:
              const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding:
              const EdgeInsets.symmetric(horizontal: 8),

          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatDayLabel(widget.date),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isWeekend
                      ? primaryOrange
                      : Colors.black,
                ),
              ),
              Text(
                formatDayDate(widget.date),
                style: const TextStyle(
                  fontSize: 12,
                  color:
                      Color.fromARGB(255, 135, 135, 135),
                ),
              ),
            ],
          ),

          children: [
            if (dayEntries.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Keine Rezepte',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: dayEntries
                      .map(
                        (entry) => _buildRecipeItem(
                          context,
                          ref,
                          entry,
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeItem(
  BuildContext context,
  WidgetRef ref,
  MealPlannerEntry entry,
) {
    final timeText = TimeFormatter.formatCookingTime(
      entry.cookHours,
      entry.cookMinutes,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color.fromARGB(255, 250, 229, 127).withValues(alpha: 0.3),
            const Color.fromARGB(255, 254, 214, 192).withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),

        // Depressed effect
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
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
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          onTap: () {
            Navigator.pushNamed(
              context,
              '/recipe-detail',
              arguments: entry.recipeId, 
            );
          },
          title: Text(entry.title),
          subtitle: Row(
            children: [
              const Icon(
                Icons.schedule,
                size: 12,
                color: Colors.grey,
              ),
              const SizedBox(width: 4),
              Text(
                timeText,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color.fromARGB(255, 110, 108, 108),
                ),
              ),
            ],
          ),

          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_calendar),
                onPressed: () async {
                  final selectedDate =
                      await showDialog<DateTime>(
                    context: context,
                    builder: (_) =>
                        const AddToMealPlannerDialog( mode: MealPlannerDialogMode.move,),
                  );

                  if (selectedDate == null) return;

                  try {
                    await ref
                        .read(
                          mealPlannerRecipesProvider
                              .notifier,
                        )
                        .moveEntry(
                          entryId: entry.id,
                          newDate: selectedDate,
                        );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Dieses Rezept gibt es bereits an diesem Tag',
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
              // delete
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () async {
                  final confirm =
                      await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title:
                          const Text('Rezept entfernen'),
                      content: const Text(
                        'Möchtest du dieses Rezept wirklich entfernen?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child:
                              const Text('Abbrechen'),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child:
                              const Text('Entfernen'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    ref
                        .read(mealPlannerRecipesProvider
                            .notifier)
                        .deleteEntry(entry.id);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
