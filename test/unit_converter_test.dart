import 'package:flutter_test/flutter_test.dart';
import 'package:sharecook/shared/enums/unit.dart';
import 'package:sharecook/shared/number_utils.dart';
import 'package:sharecook/shared/unit_converter.dart';

void main() {
  group('round1', () {
    test('rounds to one decimal place', () {
      expect(round1(1.234), 1.2);
      expect(round1(1.256), 1.3);
      expect(round1(-1.55), -1.6);
      expect(round1(100.0), 100.0);
    });
  });

  group('unit conversion', () {
    test('converts kilograms and liters to their base unit', () {
      expect(toBase(1.5, Unit.kilogram), 1500);
      expect(toBase(0.25, Unit.liter), 250);
    });

    test('converts base amounts back to the given unit', () {
      expect(fromBase(1500, Unit.kilogram), 1.5);
      expect(fromBase(250, Unit.liter), 0.3);
    });

    test('keeps countable units unchanged', () {
      expect(toBase(3, Unit.piece), 3);
      expect(fromBase(2, Unit.tablespoon), 2);
    });
  });

  group('Unit.fromString', () {
    test('finds a unit by abbreviation, ignoring case', () {
      expect(Unit.fromString('kg'), Unit.kilogram);
      expect(Unit.fromString('EL'), Unit.tablespoon);
      expect(Unit.fromString('el'), Unit.tablespoon);
    });

    test('finds a unit by display name', () {
      expect(Unit.fromString('Teelöffel'), Unit.teaspoon);
    });

    test('returns null for unknown units', () {
      expect(Unit.fromString('Eimer'), isNull);
    });
  });
}
