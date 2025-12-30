import '../../../models/week_range.dart';

class MealPlannerState {
  final WeekRange week;

  MealPlannerState({
    required this.week,
  });

  MealPlannerState copyWith({
    WeekRange? week,
  }) {
    return MealPlannerState(
      week: week ?? this.week,
    );
  }
}
