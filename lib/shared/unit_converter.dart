import 'enums/unit.dart';
import 'number_utils.dart';

/// Converts an amount from a specific unit to its base unit equivalent.
///
/// This function converts measurements from various cooking units to their
/// standardized base units for consistent calculations and storage.
/// Base units are defined as:
/// - Mass: grams (g)
/// - Volume: milliliters (ml)
/// - Count: pieces (stk)
///
/// The conversion applies the unit's conversion factor and rounds the result
/// to one decimal place for consistency.
///
/// Parameters:
/// - [amount]: The quantity to convert (e.g., 2.5, 100, 0.75)
/// - [unit]: The source unit of measurement (e.g., kg, L, tbsp)
///
/// Returns a [double] representing the equivalent amount in base units.
///
/// Examples:
/// ```dart
/// // Mass conversions
/// toBase(1, Unit.kilogram)      // 1000.0 grams
/// toBase(250, Unit.gram)        // 250.0 grams
/// toBase(2, Unit.tablespoon)    // 30.0 grams (assuming tbsp = 15g)
///
/// // Volume conversions
/// toBase(1, Unit.liter)         // 1000.0 milliliters
/// toBase(500, Unit.milliliter)  // 500.0 milliliters
/// toBase(3, Unit.teaspoon)      // 15.0 milliliters (assuming tsp = 5ml)
///
/// // Count conversions
/// toBase(2, Unit.piece)         // 2.0 pieces
/// ```
///
/// Common use cases:
/// - Standardizing ingredient amounts for nutritional calculations
/// - Merging shopping list items with different units
/// - Storing amounts in a consistent format in the database
/// - Comparing quantities across different unit types
///
/// Note: Uses [round1] to ensure consistent single-decimal precision.
double toBase(double amount, Unit unit) {
  return round1(amount * unit.toBaseFactor);
}


/// Converts an amount from base units to a specific unit.
///
/// This function performs the inverse operation of [toBase], converting
/// from standardized base units back to a specific display or usage unit.
/// Useful for displaying stored amounts in user-friendly units.
///
/// Parameters:
/// - [baseAmount]: The amount in base units (grams, milliliters, or pieces)
/// - [unit]: The target unit to convert to (e.g., kg, L, tbsp)
///
/// Returns a [double] representing the equivalent amount in the target unit.
///
/// Examples:
/// ```dart
/// // Mass conversions
/// fromBase(1000, Unit.kilogram)   // 1.0 kilogram
/// fromBase(250, Unit.gram)        // 250.0 grams
/// fromBase(30, Unit.tablespoon)   // 2.0 tablespoons (assuming tbsp = 15g)
///
/// // Volume conversions
/// fromBase(1000, Unit.liter)      // 1.0 liter
/// fromBase(500, Unit.milliliter)  // 500.0 milliliters
/// fromBase(15, Unit.teaspoon)     // 3.0 teaspoons (assuming tsp = 5ml)
///
/// // Count conversions
/// fromBase(2, Unit.piece)         // 2.0 pieces
/// ```
///
/// Common use cases:
/// - Displaying stored amounts in user-preferred units
/// - Converting calculated totals for recipe scaling
/// - Presenting merged quantities in appropriate units
/// - Formatting amounts for shopping lists and ingredient displays
///
/// Note: Uses [round1] to ensure consistent single-decimal precision.
/// Division by zero is prevented by unit conversion factors (always > 0).
double fromBase(double baseAmount, Unit unit) {
  return round1(baseAmount / unit.toBaseFactor);
}
