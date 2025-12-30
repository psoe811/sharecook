import 'package:intl/intl.dart';

String formatWeekRange(DateTime start, DateTime end) {
  final startFmt = DateFormat('dd.MM').format(start);
  final endFmt = DateFormat('dd.MM.yyyy').format(end);
  return '$startFmt – $endFmt';
}

String formatDayLabel(DateTime date) {
  return DateFormat('EEEE', 'de').format(date); 
}

String formatDayDate(DateTime date) {
  return DateFormat('dd.MMM').format(date);
}

String formatDayShort(DateTime date) {
  return DateFormat('dd.MM').format(date);
}

