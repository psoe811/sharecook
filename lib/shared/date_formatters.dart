import 'package:intl/intl.dart';

/// Formats a date range representing a week into a localized string.
///
/// This function creates a human-readable week range display in the format:
/// `DD.MM – DD.MM.YYYY`
/// 
/// The start date shows only day and month, while the end date includes
/// the year for context. This format is commonly used in calendar views
/// and date range displays.
///
/// Parameters:
/// - [start]: The start date of the week (DateTime)
/// - [end]: The end date of the week (DateTime)
///
/// Returns a [String] in the format `DD.MM – DD.MM.YYYY`
///
/// Example:
/// ```dart
/// final monday = DateTime(2024, 3, 4);
/// final sunday = DateTime(2024, 3, 10);
/// final range = formatWeekRange(monday, sunday); // "04.03 – 10.03.2024"
/// ```
String formatWeekRange(DateTime start, DateTime end) {
  final startFmt = DateFormat('dd.MM').format(start);
  final endFmt = DateFormat('dd.MM.yyyy').format(end);
  return '$startFmt – $endFmt';
}

/// Formats a date to show the full day name in German.
///
/// Returns the localized day name (e.g., "Montag", "Dienstag") for a given date.
/// This is useful for calendar headers and day labels in German-language interfaces.
///
/// Parameters:
/// - [date]: The date to format (DateTime)
///
/// Returns a [String] containing the full German day name
///
/// Example:
/// ```dart
/// final date = DateTime(2024, 3, 4); // A Monday
/// final dayName = formatDayLabel(date); // "Montag"
/// ```
String formatDayLabel(DateTime date) {
  return DateFormat('EEEE', 'de').format(date); 
}

/// Formats a date to show day and abbreviated month.
///
/// Creates a compact date representation in the format: `DD.MMM`
/// where MMM is a three-letter month abbreviation (e.g., "Jan", "Feb", "Mär").
/// This format is useful for space-constrained displays like calendar cells.
///
/// Parameters:
/// - [date]: The date to format (DateTime)
///
/// Returns a [String] in the format `DD.MMM`
///
/// Example:
/// ```dart
/// final date = DateTime(2024, 3, 4);
/// final formatted = formatDayDate(date); // "04.Mär"
/// ```
String formatDayDate(DateTime date) {
  return DateFormat('dd.MMM').format(date);
}

/// Formats a date to show day and month in numerical format.
///
/// Creates a compact numerical date representation in the format: `DD.MM`
/// This format is commonly used for short date displays and is locale-independent.
///
/// Parameters:
/// - [date]: The date to format (DateTime)
///
/// Returns a [String] in the format `DD.MM`
///
/// Example:
/// ```dart
/// final date = DateTime(2024, 3, 4);
/// final formatted = formatDayShort(date); // "04.03"
/// ```
String formatDayShort(DateTime date) {
  return DateFormat('dd.MM').format(date);
}

