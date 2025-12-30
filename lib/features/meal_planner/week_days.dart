List<DateTime> generateWeekDays(DateTime weekStart) {
  return List.generate(
    7,
    (index) => weekStart.add(Duration(days: index)),
  );
}
