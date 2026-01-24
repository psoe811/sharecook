/// Rounds a double value to one decimal place.
///
/// This utility function provides consistent single-decimal rounding
/// for numerical values throughout the application. It uses the standard
/// rounding method (round half up) and ensures consistent precision
/// for display and calculation purposes.
///
/// Parameters:
/// - [v]: The double value to round (can be any valid double)
///
/// Returns a [double] value rounded to one decimal place.
///
/// Examples:
/// ```dart
/// round1(1.234)  // returns 1.2
/// round1(1.256)  // returns 1.3
/// round1(0.0)    // returns 0.0
/// round1(-1.55)  // returns -1.6
/// round1(100.0)  // returns 100.0
/// ```
///
/// Common use cases:
/// - Formatting ingredient amounts for display
/// - Rounding nutritional values
/// - Preparing calculated values for UI presentation
/// - Ensuring consistent precision in shopping list calculations
///
/// Note: This function does not handle NaN or infinite values specially.
/// For production use with user input, consider validating inputs first.
double round1(double v) => (v * 10).roundToDouble() / 10;
