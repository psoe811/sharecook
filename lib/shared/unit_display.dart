import 'enums/unit.dart';
import 'number_utils.dart';

class DisplayAmount {
  final double amount;
  final Unit unit;

  DisplayAmount(this.amount, this.unit);
}

DisplayAmount toDisplayAmount({
  required double amountBase,
  required Unit preferredUnit,
}) {
  // WEIGHT
  if (preferredUnit.category == UnitCategory.weight) {
    // amountBase в граммах
    if (amountBase >= 1000) {
      return DisplayAmount(
        round1(amountBase / 1000),
        Unit.kilogram,
      );
    } else {
      return DisplayAmount(
        round1(amountBase),
        Unit.gram,
      );
    }
  }

  // VOLUME
  if (preferredUnit.category == UnitCategory.volume) {
    // amountBase в миллилитрах
    if (amountBase >= 1000) {
      return DisplayAmount(
        round1(amountBase / 1000),
        Unit.liter,
      );
    } else {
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
