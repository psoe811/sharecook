import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../state/meal_planner_provider.dart';
import '../state/meal_planner_recipes_provider.dart';
import '../week_days.dart';
import '../widgets/week_header.dart';
import '../../../shared/date_formatters.dart';
import '../../../shared/enums/meal_planner_dialog_mode.dart';
import '../../../models/meal_planner_entry.dart';
import 'add_to_meal_planner_dialog.dart';
import '../../../shared/widgets/time_formatter.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';

/// Mobile layout for the meal planner page.
///
/// Provides a vertical accordion-based interface for mobile users with:
/// - Page title
/// - Week navigation controls
/// - Expandable day sections (accordions)
/// - Recipe list within each day
/// - Move and delete functionality for recipes
/// - Add recipe button
/// - Responsive footer
///
/// Optimized for touch interaction on smaller screens with expandable sections.
class MealPlannerMobile extends ConsumerWidget {
  const MealPlannerMobile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Logic for fetching meal entries and generating current week days
    final entriesAsync = ref.watch(mealPlannerRecipesProvider);
    final week = ref.watch(mealPlannerProvider).week;
    final days = generateWeekDays(week.start);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page title
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 16),
                child: Text(
                  'Wochenplaner',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),

              // Week navigation
              const WeekHeader(),

              const SizedBox(height: 16),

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
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                )
              else
                // Day accordions
                for (final day in days) DayAccordion(date: day),

              const SizedBox(height: 32),
            ],
          ),
        ),

        const SizedBox(height: 80),
        const ResponsiveFooter(),
      ],
    );
  }
}

/// Expandable accordion section for a single day in the mobile meal planner.
///
/// Displays scheduled recipes for a specific [date] and allows users to 
/// add, move, or delete entries.
class DayAccordion extends ConsumerStatefulWidget {
  final DateTime date;

  const DayAccordion({super.key, required this.date});

  @override
  ConsumerState<DayAccordion> createState() => _DayAccordionState();
}

class _DayAccordionState extends ConsumerState<DayAccordion> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(mealPlannerRecipesProvider);
    final entries = entriesAsync.value ?? [];

    /// Checks if two DateTime objects represent the same calendar day.
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    final dayEntries =
        entries.where((e) => sameDay(e.date, widget.date)).toList();

    final isWeekend = widget.date.weekday == DateTime.saturday ||
        widget.date.weekday == DateTime.sunday;

    final now = DateTime.now();
    final isToday = widget.date.year == now.year &&
        widget.date.month == now.month &&
        widget.date.day == now.day;

    final bool isDarkTheme =
        Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        decoration: BoxDecoration(
          color: isToday
              ? (isDarkTheme
                  ? AppPalette.blueDark
                  : AppPalette.blueLightDark)
              : (_expanded
                  ? Theme.of(context).colorScheme.surfaceContainer
                  : (isDarkTheme
                      ? AppPalette.hoverBlueSoftDark
                      : AppPalette.hoverBlueLight)),
          border: Border.all(
            color: isToday
                ? AppPalette.hoverBlueOutline
                : AppPalette.lightGray2,
            width: isToday ? 2 : 1,
          ),
        ),
        child: ExpansionTile(
          onExpansionChanged: (value) {
            setState(() => _expanded = value);
          },
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 8),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatDayLabel(widget.date),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isWeekend
                      ? AppPalette.primary
                      : (_expanded
                          ? (isDarkTheme
                              ? AppPalette.grey25
                              : AppPalette.grey870)
                          : (isDarkTheme
                              ? AppPalette.grey800
                              : AppPalette.grey700)),
                ),
              ),
              Text(
                formatDayDate(widget.date),
                style: TextStyle(
                  fontSize: 12,
                  color: _expanded
                      ? (isDarkTheme
                          ? AppPalette.grey25
                          : AppPalette.grey870)
                      : (isDarkTheme
                          ? AppPalette.grey800
                          : AppPalette.grey800),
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
                  style: TextStyle(color: AppPalette.grey600),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: dayEntries
                      .map((entry) =>
                          _buildRecipeItem(context, ref, entry))
                      .toList(),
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
                child: const Text('+ Rezept',
                    style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a list item widget for a single recipe entry.
  ///
  /// Displays recipe title, cooking time, and action buttons (move/delete).
  /// Uses gradient background and theme-aware styling.
  /// 
  /// Includes functionality to:
  /// Navigate to details via [entry.recipeId].
  /// Move the entry to a different date via [moveEntry].
  /// Remove the entry via [deleteEntry].
  /// 
  /// [context] : Build context for navigation and theming
  /// [ref] : WidgetRef for accessing providers
  /// [entry] : The meal planner entry to display
  /// Returns: A styled ListTile widget for the recipe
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
        gradient: AppGradients.cardPlaner(context),
        borderRadius: BorderRadius.circular(12),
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
          title:
              Text(entry.title, style: TextStyle(color: AppPalette.grey870)),
          subtitle: Row(
            children: [
              const Icon(Icons.schedule,
                  size: 12, color: AppPalette.grey500),
              const SizedBox(width: 4),
              Text(
                timeText,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppPalette.grey500,
                ),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Move button
              IconButton(
                icon: const Icon(Icons.edit_calendar,
                    color: AppPalette.grey870),
                onPressed: ()  {
                  () async {
                    final selectedDate = await showDialog<DateTime>(
                      context: context,
                      builder: (_) => const AddToMealPlannerDialog(
                        mode: MealPlannerDialogMode.move,
                      ),
                    );

                    if (selectedDate == null) return;

                    try {
                      await ref
                          .read(mealPlannerRecipesProvider.notifier)
                          .moveEntry(
                            entryId: entry.id,
                            newDate: selectedDate,
                          );
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Dieses Rezept gibt es bereits an diesem Tag',
                            ),
                          ),
                        );
                      }
                    }
                  }();
                },
              ),
              // Delete button
              IconButton(
                icon:
                    const Icon(Icons.close, color: AppPalette.grey870),
                onPressed: ()  {
                  () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Rezept entfernen'),
                        content: const Text(
                            'Möchtest du dieses Rezept wirklich entfernen?'),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: const Text('Abbrechen'),
                          ),
                          ElevatedButton(
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: const Text('Entfernen'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      ref
                          .read(mealPlannerRecipesProvider.notifier)
                          .deleteEntry(entry.id);
                    }
                  }(); 
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
