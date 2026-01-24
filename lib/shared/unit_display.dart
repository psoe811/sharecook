import 'enums/unit.dart';
import 'number_utils.dart';

/// Represents an amount with its associated display unit.
///
/// This class encapsulates a quantity along with the unit in which
/// it should be displayed to the user. It's used to maintain the
/// relationship between a numerical amount and its presentation unit
/// throughout the application's UI layer.
///
/// Example usage:
/// ```dart
/// final display = DisplayAmount(2.5, Unit.kilogram);
/// print('${display.amount} ${display.unit.displayName}'); // "2.5 Kilogramm"
/// ```
class DisplayAmount {
  /// The numerical amount to display.
  ///
  /// Already rounded to an appropriate precision for user display.
  /// Typically rounded to one decimal place using [round1].
  final double amount;

  /// The unit in which the amount should be displayed.
  ///
  /// Determines both the unit label and potentially the scaling
  /// of the amount (e.g., grams vs kilograms).
  final Unit unit;

  /// Creates a [DisplayAmount] instance.
  ///
  /// - [amount]: The numerical amount (should be rounded for display)
  /// - [unit]: The display unit for this amount
  DisplayAmount(this.amount, this.unit);
}

/// Converts a base amount to a user-friendly display amount with automatic unit scaling.
///
/// This function intelligently chooses the most appropriate unit for displaying
/// a given amount, based on the amount's magnitude and the user's preferred unit category.
/// It follows these rules:
///
/// 1. **Weight amounts** (grams base):
///    - ≥ 1000 grams → converts to kilograms (divides by 1000)
///    - < 1000 grams → stays in grams
///
/// 2. **Volume amounts** (milliliters base):
///    - ≥ 1000 milliliters → converts to liters (divides by 1000)
///    - < 1000 milliliters → stays in milliliters
///
/// 3. **Count amounts** (pieces base) and non-convertible units:
///    - Uses the preferred unit directly without scaling
///
/// The function always rounds amounts to one decimal place for consistent display.
///
/// Parameters:
/// - [amountBase]: The amount in base units (grams for weight, ml for volume, pieces for count)
/// - [preferredUnit]: The user's preferred unit, used to determine the category and fallback
///
/// Returns a [DisplayAmount] containing the scaled amount and appropriate display unit.
///
/// Examples:
/// ```dart
/// // Weight conversions
/// toDisplayAmount(amountBase: 1500, preferredUnit: Unit.gram)   
///   // DisplayAmount(1.5, Unit.kilogram)
/// toDisplayAmount(amountBase: 500, preferredUnit: Unit.gram)    
///   // DisplayAmount(500, Unit.gram)
/// toDisplayAmount(amountBase: 2500, preferredUnit: Unit.kilogram)
///   // DisplayAmount(2.5, Unit.kilogram)
///
/// // Volume conversions  
/// toDisplayAmount(amountBase: 1500, preferredUnit: Unit.milliliter)
///   // DisplayAmount(1.5, Unit.liter)
/// toDisplayAmount(amountBase: 500, preferredUnit: Unit.milliliter)
///   // DisplayAmount(500, Unit.milliliter)
///
/// // Count conversions (no scaling)
/// toDisplayAmount(amountBase: 3, preferredUnit: Unit.piece)
///   // DisplayAmount(3, Unit.piece)
/// toDisplayAmount(amountBase: 0.5, preferredUnit: Unit.tablespoon)
///   // DisplayAmount(0.5, Unit.tablespoon) // non-convertible unit
/// ```
///
/// Use cases:
/// - Formatting ingredient amounts for recipe displays
/// - Presenting shopping list quantities in user-friendly units
/// - Displaying scaled recipe amounts in appropriate units
/// - Ensuring consistent unit presentation across the application
///
/// Note: The function assumes base amounts are positive. For negative amounts,
/// the scaling logic still applies, but negative quantities are rare in cooking.
DisplayAmount toDisplayAmount({
  required double amountBase,
  required Unit preferredUnit,
}) {
  // WEIGHT category (base unit: grams)
  if (preferredUnit.category == UnitCategory.weight) {
    // Convert to kilograms if 1000g or more
    if (amountBase >= 1000) {
      return DisplayAmount(
        round1(amountBase / 1000),
        Unit.kilogram,
      );
    } else {
      // Stay in grams for smaller amounts
      return DisplayAmount(
        round1(amountBase),
        Unit.gram,
      );
    }
  }

  // VOLUME category (base unit: milliliters)
  if (preferredUnit.category == UnitCategory.volume) {
    // Convert to liters if 1000ml or more
    if (amountBase >= 1000) {
      // Stay in milliliters for smaller amounts
      return DisplayAmount(
        round1(amountBase / 1000),
        Unit.liter,
      );
    } else {
      // COUNT category or non-convertible units (base unit: pieces or unit-specific)
      // Use preferred unit directly without scaling
      return DisplayAmount(
        round1(amountBase),
        Unit.milliliter,
      );
    }
  }

  // COUNT / non-convertible
  return DisplayAmount(
    round1(amountBase),
    preferredUnit,
  );
}
