import '../../../models/week_range.dart';

/// State class representing the current state of the meal planner.
///
/// Contains all the UI state needed for the meal planner, currently
/// focused on week navigation. Can be extended with additional state
/// properties as the feature grows.
///
/// ## Current State Properties
/// [week]: The currently displayed week range in the planner
///
/// ## Example
/// ```dart
/// // Create initial state with current week
/// final state = MealPlannerState(week: WeekRange.current());
///
/// // Create a copy with updated week
/// final nextWeekState = state.copyWith(week: state.week.next());
/// ```
class MealPlannerState {
  final WeekRange week;

  MealPlannerState({
    required this.week,
  });

  /// Creates a copy of this state with the specified fields replaced.
  ///
  /// Uses the copy-with pattern for immutable state updates. Fields not
  /// specified retain their current values.
  ///
  /// [week] Optional new week range to use
  /// Returns: New [MealPlannerState] instance with updated values
  MealPlannerState copyWith({
    WeekRange? week,
  }) {
    return MealPlannerState(
      week: week ?? this.week,
    );
  }
}
