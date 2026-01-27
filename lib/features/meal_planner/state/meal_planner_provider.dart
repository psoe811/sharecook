import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'meal_planner_controller.dart';
import 'meal_planner_state.dart';

/// Riverpod provider for the meal planner state management.
///
/// Exposes the [MealPlannerController] to the widget tree, providing
/// access to week navigation state and actions. Widgets can use this
/// provider to:
/// - Watch the current week state
/// - Trigger week navigation (next/previous/current)
/// - React to week changes
///
/// ## Usage Examples
///
/// ### Watching the current week
/// ```dart
/// final week = ref.watch(mealPlannerProvider.select((state) => state.week));
/// ```
///
/// ### Navigating to next week
/// ```dart
/// ref.read(mealPlannerProvider.notifier).nextWeek();
/// ```
///
/// ### Getting the full state
/// ```dart
/// final state = ref.watch(mealPlannerProvider);
/// ```
final mealPlannerProvider =
    NotifierProvider<MealPlannerController, MealPlannerState>(
  MealPlannerController.new,
);
