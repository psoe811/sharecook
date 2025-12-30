import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/meal_planner_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final mealPlannerRepositoryProvider = Provider<MealPlannerRepository>((ref) {
  return MealPlannerRepository(Supabase.instance.client);
});
