import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/meal_planner_entry.dart';

/// Repository for managing meal planner data in the Supabase database.
///
/// Handles all CRUD operations related to meal planner entries:
/// - Fetching entries for a specific week
/// - Adding new entries
/// - Updating entry dates (for moving recipes)
/// - Deleting entries
///
/// All operations are scoped to the authenticated user and properly
/// filter data based on user ID to ensure data isolation.
class MealPlannerRepository {
  final SupabaseClient _client;

  MealPlannerRepository(this._client);

  /// Fetches all meal planner entries for a user within a specific week.
  ///
  /// Retrieves entries from the `meal_planner_entries` table with
  /// related recipe data (name, cooking time) joined from the `recipes` table.
  /// Results are ordered by date for consistent display.
  ///
  /// [userId] ID of the authenticated user
  /// [weekStart] Start date of the week (inclusive)
  /// [weekEnd] End date of the week (inclusive)
  /// Returns: List of [MealPlannerEntry] objects for the specified week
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

  /// Converts a DateTime object to a YYYY-MM-DD formatted string.
  ///
  /// Used for database queries to ensure proper date filtering
  /// without time component interference.
  ///
  /// [d] DateTime object to format
  /// Returns: Date string in 'YYYY-MM-DD' format
  String _toDateOnly(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
  }

  /// Deletes a meal planner entry by its ID.
  ///
  /// [entryId] The unique ID of the entry to delete
  Future<void> deleteEntry(String entryId) async {
    await _client
        .from('meal_planner_entries')
        .delete()
        .eq('id', entryId);
  }

  /// Updates the date of an existing meal planner entry.
  ///
  /// Used when moving a recipe to a different day in the planner.
  ///
  /// [entryId] The unique ID of the entry to update
  /// [newDate] The new date for the entry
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

  /// Adds a new recipe to the user's meal planner.
  ///
  /// Creates a new entry linking a user, recipe, and specific date.
  ///
  /// [userId] ID of the authenticated user
  /// [recipeId] ID of the recipe to add
  /// [date] Date when the recipe is planned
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
