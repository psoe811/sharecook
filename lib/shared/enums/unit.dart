enum Unit {
  gram('g', 'Gramm',1),
  kilogram('kg', 'Kilogramm', 1000),
  milliliter('ml', 'Milliliter', 1),
  liter('l', 'Liter', 1000),

  piece('Stk', 'Stück', 1),
  pinch('Prise', 'Prise', 1),
  clove('Zehe', 'Knoblauchzehe', 1),
  slice('Scheibe', 'Scheibe', 1),
  bunch('Bund', 'Bund', 1),

  teaspoon('TL', 'Teelöffel', 1),
  tablespoon('EL', 'Esslöffel', 1),
  cup('Tasse', 'Tasse', 1),
  drop('Tropfen', 'Tropfen', 1),

  packet('Pck', 'Packung', 1),
  can('Dose', 'Dose', 1),
  bottle('Flasche', 'Flasche', 1),
  bag('Beutel', 'Beutel', 1),
  jar('Glas', 'Glas', 1);

  final String abbreviation; 
  final String displayName;   // Full name in German
  final double toBaseFactor;

  const Unit(this.abbreviation, this.displayName, this.toBaseFactor);

    // Search by abbreviation or name
  static Unit? fromString(String value) {
    final lowerValue = value.toLowerCase();
    
    // Abbreviation
    final byAbbr = Unit.values.where(
      (u) => u.abbreviation.toLowerCase() == lowerValue,
    );
    if (byAbbr.isNotEmpty) return byAbbr.first;

    // Display name
    final byName = Unit.values.where(
      (u) => u.displayName.toLowerCase() == lowerValue,
    );
    if (byName.isNotEmpty) return byName.first;

    return null;
  }


  @override
  String toString() => abbreviation;
}

enum UnitCategory {
  weight,
  volume,
  count,
}

extension UnitConversion on Unit {
  /// Категория единицы (что с чем можно суммировать)
  UnitCategory get category {
    switch (this) {
      // вес
      case Unit.gram:
      case Unit.kilogram:
        return UnitCategory.weight;

      // объем
      case Unit.milliliter:
      case Unit.liter:
        return UnitCategory.volume;

      // всё остальное — штуки
      default:
        return UnitCategory.count;
    }
  }

  /// коэффициент перевода в базовую единицу
  /// gram / ml / piece = 1
  double get toBaseFactor {
    switch (this) {
      case Unit.kilogram:
      case Unit.liter:
        return 1000;

      default:
        return 1;
    }
  }

  bool get isConvertible =>
    this == Unit.gram ||
    this == Unit.kilogram ||
    this == Unit.milliliter ||
    this == Unit.liter;

  Unit? get largerUnit {
    switch (this) {
      case Unit.gram:
        return Unit.kilogram;
      case Unit.milliliter:
        return Unit.liter;
      default:
        return null;
    }
  }

}

