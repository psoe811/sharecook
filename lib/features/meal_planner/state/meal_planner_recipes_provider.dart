import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/auth_provider.dart';
import '../../../models/meal_planner_entry.dart';
import 'meal_planner_provider.dart';
import 'meal_planner_repo_provider.dart';

final mealPlannerRecipesProvider =
    AsyncNotifierProvider<MealPlannerRecipesNotifier, List<MealPlannerEntry>>(
  MealPlannerRecipesNotifier.new,
);

class MealPlannerRecipesNotifier
    extends AsyncNotifier<List<MealPlannerEntry>> {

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

  //  transferring the recipe to another day (drag & drop)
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
