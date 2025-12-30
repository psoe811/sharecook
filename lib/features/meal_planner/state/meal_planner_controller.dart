import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'meal_planner_state.dart';
import '../../../models/week_range.dart';

class MealPlannerController extends Notifier<MealPlannerState> {
  @override
  MealPlannerState build() {
    return MealPlannerState(
      week: WeekRange.current(),
    );
  }

  void nextWeek() {
    state = state.copyWith(
      week: state.week.next(),
    );
  }

  void previousWeek() {
    state = state.copyWith(
      week: state.week.previous(),
    );
  }

  void goToCurrentWeek() {
    state = state.copyWith(
      week: WeekRange.current(),
    );
  }
}
