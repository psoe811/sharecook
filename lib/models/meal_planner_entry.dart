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
