import 'enums/unit.dart';
import 'number_utils.dart';

double toBase(double amount, Unit unit) {
  return round1(amount * unit.toBaseFactor);
}

double fromBase(double baseAmount, Unit unit) {
  return round1(baseAmount / unit.toBaseFactor);
}
