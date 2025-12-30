import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/shared/constants.dart';

import '../../../shared/date_formatters.dart';
import '../../../models/meal_planner_entry.dart';
import '../../../models/drag_meal_entry.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';
import 'recipe_card.dart';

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

    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    final dayEntries = entries.where((e) => sameDay(e.date, date)).toList();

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
        return !sameDay(details.data.fromDate, date);
      },
      onAcceptWithDetails: (details) {
        onMove?.call(details.data.entryId, date);
      },
      builder: (context, candidateData, rejectedData) {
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
            ? primaryOrange
            : Colors.black;

        final headerSubTextColor = const Color.fromARGB(255, 135, 135, 135);

        return Container(
          width: 153, 
          decoration: BoxDecoration(
            color: isToday
                ? Colors.blue.shade50
                : (isHovering ? Colors.blue.shade50 : Colors.white),
            border: Border.all(
              color: isToday
                  ? Colors.blue.shade400
                  : Colors.grey.shade300,
              width: isToday ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              // Header week day
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isToday
                    ? Colors.blue.shade100
                    : Colors.blue.shade50,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300),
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

              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: dayEntries.isEmpty
                      ? const Center(
                          child: Text(
                            'Keine Rezepte',
                            style: TextStyle(color: Colors.grey),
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
                              onDelete: () async {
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

              // add button
              Padding(
                padding: const EdgeInsets.all(6),
                child: OutlinedButton(
                  onPressed: () {
                    // TODO: add recipe to this date
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(32),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  child: const Text(
                    '+ Rezept hinzufügen',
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
