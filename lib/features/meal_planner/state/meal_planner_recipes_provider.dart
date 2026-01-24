import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/auth_provider.dart';
import '../../../models/meal_planner_entry.dart';
import 'meal_planner_provider.dart';
import 'meal_planner_repo_provider.dart';

/// Riverpod provider for meal planner entries state management.
///
/// Manages the list of meal planner entries for the currently displayed week.
/// Automatically updates when the week changes or when entries are modified.
/// Handles all CRUD operations for meal planner entries with proper
/// authentication checks and error handling.
final mealPlannerRecipesProvider =
    AsyncNotifierProvider<MealPlannerRecipesNotifier, List<MealPlannerEntry>>(
  MealPlannerRecipesNotifier.new,
);

/// Notifier class for managing meal planner entries state.
///
/// Handles loading, adding, moving, and deleting meal planner entries.
/// Integrates with authentication state and week navigation to provide
/// a synchronized view of the user's weekly meal plan.
class MealPlannerRecipesNotifier
    extends AsyncNotifier<List<MealPlannerEntry>> {

  /// Builds the initial state by loading meal planner entries for the current week.
  ///
  /// Automatically fetches entries when:
  /// - User authentication state changes
  /// - Current week changes
  /// - Provider is first initialized
  ///
  /// Returns empty list if user is not authenticated.
  @override
  Future<List<MealPlannerEntry>> build() async {
    final userId = ref.watch(
      authProvider.select((a) => a.asData?.value.userId),
    );

    final isAuthenticated = ref.watch(
      authProvider.select((a) => a.asData?.value.isAuthenticated),
    );

    final week = ref.watch(mealPlannerProvider.select((s) => s.week));

    final repo = ref.read(mealPlannerRepositoryProvider);

    if (userId == null || isAuthenticated != true) {
      return [];
    }

    return repo.fetchEntriesForWeek(
      userId,
      week.start,
      week.end,
    );
  }

  /// Reloads meal planner entries from the database.
  ///
  /// Useful for manual refresh after modifications or when
  /// synchronization with backend is needed.
  Future<void> reload() async {
    final repo = ref.read(mealPlannerRepositoryProvider);
    final auth = ref.read(authProvider).asData?.value;

    if (auth == null || !auth.isAuthenticated) return;

    final week = ref.read(mealPlannerProvider).week;

    state = const AsyncValue.loading();

    try {
      final data = await repo.fetchEntriesForWeek(
        auth.userId!,
        week.start,
        week.end,
      );
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Adds a new recipe to the meal planner.
  ///
  /// Performs duplicate check to prevent adding the same recipe
  /// to the same day multiple times.
  ///
  /// [recipeId] ID of the recipe to add
  /// [date] Date when the recipe should be scheduled
  /// Throws: 'RECIPE_ALREADY_EXISTS' exception if duplicate is detected
  Future<void> addEntry({
    required String recipeId,
    required DateTime date,
  }) async {
    final repo = ref.read(mealPlannerRepositoryProvider);
    final auth = ref.read(authProvider).asData?.value;

    if (auth == null || !auth.isAuthenticated) return;

    List<MealPlannerEntry> current;

    if (state.hasValue) {
      current = state.value!;
    } else {
      // if the state is not ready yet, load directly
      final week = ref.read(mealPlannerProvider).week;
      current = await repo.fetchEntriesForWeek(
        auth.userId!,
        week.start,
        week.end,
      );
    }

    /// Checks if two DateTime objects represent the same calendar day.
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    final alreadyExists = current.any(
      (e) =>
          e.recipeId == recipeId &&
          sameDay(e.date, date),
    );

    if (alreadyExists) {
      throw Exception('RECIPE_ALREADY_EXISTS');
    }

    await repo.addEntry(
      userId: auth.userId!,
      recipeId: recipeId,
      date: date,
    );

    await reload();
  }

  /// Moves a recipe to a different day (drag & drop operation).
  ///
  /// Updates the date of an existing meal planner entry and performs
  /// duplicate check to prevent scheduling conflicts.
  ///
  /// [entryId] ID of the meal planner entry to move
  /// [newDate] New date for the recipe
  /// Throws: 'RECIPE_ALREADY_EXISTS' exception if recipe already exists on target date
  Future<void> moveEntry({
    required String entryId,
    required DateTime newDate,
  }) async {
    final repo = ref.read(mealPlannerRepositoryProvider);
    final auth = ref.read(authProvider).asData?.value;

    if (auth == null) return;

    List<MealPlannerEntry> current;

    if (state.hasValue) {
      current = state.value!;
    } else {
      final week = ref.read(mealPlannerProvider).week;
      current = await repo.fetchEntriesForWeek(
        auth.userId!,
        week.start,
        week.end,
      );
    }

    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    final entry = current.firstWhere((e) => e.id == entryId);

    final alreadyExists = current.any(
      (e) =>
          e.recipeId == entry.recipeId &&
          sameDay(e.date, newDate),
    );

    if (alreadyExists) {
      throw Exception('RECIPE_ALREADY_EXISTS');
    }

    await repo.updateEntryDate(
      entryId: entryId,
      newDate: newDate,
    );

    await reload();
  }

  /// Deletes a meal planner entry by its ID.
  ///
  /// Removes the entry from the database and immediately updates
  /// the local state to reflect the change.
  ///
  /// [entryId] ID of the entry to delete
  Future<void> deleteEntry(String entryId) async {
    final repo = ref.read(mealPlannerRepositoryProvider);
    await repo.deleteEntry(entryId);

    if (state.value != null) {
      state = AsyncValue.data(
        state.value!.where((e) => e.id != entryId).toList(),
      );
    }
  }
}
