import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/meal_planner_entry.dart';

class MealPlannerRepository {
  final SupabaseClient _client;

  MealPlannerRepository(this._client);

  Future<List<MealPlannerEntry>> fetchEntriesForWeek(
    String userId,
    DateTime weekStart,
    DateTime weekEnd,
  ) async {
    final response = await _client
        .from('meal_planner_entries')
        .select('''
          id,
          date,
          recipe_id,
          recipes:recipe_id (
            name,
            cook_hours,
            cook_minutes
          )
        ''')
        .eq('user_id', userId)
        .gte('date', _toDateOnly(weekStart))
        .lte('date', _toDateOnly(weekEnd))
        .order('date');

    return (response as List)
        .map((e) => MealPlannerEntry.fromJson(e))
        .toList();
  }

  String _toDateOnly(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
  }


  Future<void> deleteEntry(String entryId) async {
    await _client
        .from('meal_planner_entries')
        .delete()
        .eq('id', entryId);
  }

  Future<void> updateEntryDate({
    required String entryId,
    required DateTime newDate,
  }) async {
    await _client
        .from('meal_planner_entries')
        .update({
          'date': newDate.toIso8601String(),
        })
        .eq('id', entryId);
  }

  Future<void> addEntry({
    required String userId,
    required String recipeId,
    required DateTime date,
  }) async {
    await _client.from('meal_planner_entries').insert({
      'user_id': userId,
      'recipe_id': recipeId,
      'date': date.toIso8601String(),
    });
  }

}
