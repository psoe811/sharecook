import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/meal_planner_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Riverpod provider for the [MealPlannerRepository] dependency.
///
/// Provides a singleton instance of [MealPlannerRepository] configured
/// with the Supabase client. This provider is used to access the repository
/// throughout the meal planner feature for database operations.
///
/// ## Usage
/// ```dart
/// final repo = ref.read(mealPlannerRepositoryProvider);
/// final entries = await repo.fetchEntriesForWeek(...);
/// ```
final mealPlannerRepositoryProvider = Provider<MealPlannerRepository>((ref) {
  return MealPlannerRepository(Supabase.instance.client);
});
