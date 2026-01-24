import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'meal_planner_state.dart';
import '../../../models/week_range.dart';

/// Controller for managing meal planner navigation state.
///
/// Handles week navigation logic in the meal planner, allowing users to:
/// - Move to the next week
/// - Move to the previous week  
/// - Jump back to the current week
///
/// This controller works with [WeekRange] to manage the currently
/// displayed week and update the UI state accordingly.
class MealPlannerController extends Notifier<MealPlannerState> {
  /// Initializes the controller with the current week.
  ///
  /// Sets the initial state to display the week containing today's date.
  @override
  MealPlannerState build() {
    return MealPlannerState(
      week: WeekRange.current(),
    );
  }

  /// Navigates to the next week.
  ///
  /// Updates the state to show the week following the currently displayed week.
  void nextWeek() {
    state = state.copyWith(
      week: state.week.next(),
    );
  }

  /// Navigates to the previous week.
  ///
  /// Updates the state to show the week preceding the currently displayed week.
  void previousWeek() {
    state = state.copyWith(
      week: state.week.previous(),
    );
  }

  /// Returns to the current week (containing today's date).
  ///
  /// Resets the displayed week to the week containing the current date.
  void goToCurrentWeek() {
    state = state.copyWith(
      week: WeekRange.current(),
    );
  }
}
