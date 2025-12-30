import 'package:intl/intl.dart';

class WeekRange {
  final DateTime start; // Montag
  final DateTime end;   // Sonntag

  WeekRange({
    required this.start,
    required this.end,
  });

  factory WeekRange.current() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));

    return WeekRange(start: monday, end: sunday);
  }

  WeekRange next() {
    return WeekRange(
      start: start.add(const Duration(days: 7)),
      end: end.add(const Duration(days: 7)),
    );
  }

  WeekRange previous() {
    return WeekRange(
      start: start.subtract(const Duration(days: 7)),
      end: end.subtract(const Duration(days: 7)),
    );
  }

  String get label {
    final df = DateFormat('dd.MMM');
    return '${df.format(start)} – ${df.format(end)}';
  }
}
