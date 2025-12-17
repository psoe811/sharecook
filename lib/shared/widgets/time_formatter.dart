class TimeFormatter {
  static String formatCookingTime(int hours, int minutes) {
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