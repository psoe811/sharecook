import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'meal_planner_controller.dart';
import 'meal_planner_state.dart';

final mealPlannerProvider =
    NotifierProvider<MealPlannerController, MealPlannerState>(
  MealPlannerController.new,
);
