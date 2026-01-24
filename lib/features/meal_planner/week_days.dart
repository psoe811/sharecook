/// Generates a list of DateTime objects representing all days in a week.
///
/// Given a starting date (typically Monday), returns a list of 7 consecutive
/// dates representing Monday through Sunday of that week. This is used
/// throughout the meal planner to display and manipulate weekly schedules.
///
/// ## Example
/// ```dart
/// // If weekStart is Monday, 12 Aug 2024
/// final days = generateWeekDays(DateTime(2024, 8, 12));
/// // Returns: [Mon 12 Aug, Tue 13 Aug, ..., Sun 18 Aug]
/// ```
///
/// [weekStart] The starting date of the week (typically Monday)
/// Returns: List of 7 DateTime objects for the complete week
List<DateTime> generateWeekDays(DateTime weekStart) {
  return List.generate(
    7,
    (index) => weekStart.add(Duration(days: index)),
  );
}
