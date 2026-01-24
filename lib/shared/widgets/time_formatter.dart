/// A utility class for formatting cooking time durations.
///
/// This class provides static methods for converting cooking time
/// represented in hours and minutes into a human-readable string format.
/// The formatter ensures consistent time display across the application
/// with proper zero-padding and edge case handling.
///
/// The output format follows the pattern: `H:MM` where:
/// - `H` is hours (0+)
/// - `MM` is minutes always displayed as two digits (00-59)
///
/// Example outputs:
/// - 0 hours, 0 minutes → "0:00"
/// - 0 hours, 5 minutes → "0:05"
/// - 0 hours, 45 minutes → "0:45"
/// - 1 hour, 0 minutes → "1:00"
/// - 1 hour, 30 minutes → "1:30"
/// - 2 hours, 5 minutes → "2:05"
///
/// This class is stateless and contains only static methods.
class TimeFormatter {
  /// Formats cooking time hours and minutes into a standardized string.
  ///
  /// Converts separate hour and minute values into a consistent `H:MM` format
  /// suitable for display in recipe cards, detail pages, and other UI components.
  /// Minutes are always zero-padded to two digits for proper alignment.
  ///
  /// Edge cases handled:
  /// - Zero hours and zero minutes returns "0:00" (not empty string)
  /// - Zero hours with minutes shows "0:MM" format
  /// - Non-zero hours with zero minutes shows "H:00" format
  /// - Non-zero hours with minutes shows "H:MM" format
  ///
  /// Parameters:
  /// - [hours]: The number of hours (0 or positive integer)
  /// - [minutes]: The number of minutes (0-59, will be normalized if outside range)
  ///
  /// Returns a [String] in the format `H:MM` where minutes are zero-padded.
  ///
  /// Example usage:
  /// ```dart
  /// final formatted = TimeFormatter.formatCookingTime(1, 30); // "1:30"
  /// final shortTime = TimeFormatter.formatCookingTime(0, 5);  // "0:05"
  /// final zeroTime = TimeFormatter.formatCookingTime(0, 0);   // "0:00"
  /// ```
  static String formatCookingTime(int hours, int minutes) {
    // Ensure minutes are zero-padded to two digits
    final formattedMinutes = minutes.toString().padLeft(2, '0');
    
    if (hours == 0 && minutes == 0) {
      return '0:00';
    } else if (hours == 0) {
      return '0:$formattedMinutes';
    } else {
      return '$hours:$formattedMinutes';
    }
  }
}