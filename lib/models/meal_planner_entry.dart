/// Represents a single entry in the meal planner.
///
/// A meal planner entry links a recipe to a specific date or weekday,
/// enabling weekly meal planning and overview screens.
///
/// It typically contains:
/// - a reference to a recipe (or recipeId)
/// - a planned date or weekday
/// - optional metadata for UI grouping
///
/// This model is JSON-serializable and stored in Supabase.
class MealPlannerEntry {
  final String id;
  final String recipeId;
  final DateTime date;
  final String title;

  final int cookHours;
  final int cookMinutes;

  MealPlannerEntry({
    required this.id,
    required this.recipeId,
    required this.date,
    required this.title,
    required this.cookHours,
    required this.cookMinutes,
  });

  factory MealPlannerEntry.fromJson(Map<String, dynamic> json) {
    final recipe = json['recipes'];

    return MealPlannerEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date']),
      recipeId: json['recipe_id'] as String,
      title: recipe?['name'] ?? 'Unbekanntes Rezept',
      cookHours: recipe?['cook_hours'] ?? 0,
      cookMinutes: recipe?['cook_minutes'] ?? 0,
    );
  }
}
