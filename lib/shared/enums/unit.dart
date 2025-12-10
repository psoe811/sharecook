enum Unit {
  gram('g', 'Gramm'),
  kilogram('kg', 'Kilogramm'),
  milliliter('ml', 'Milliliter'),
  liter('l', 'Liter'),

  piece('Stk', 'Stück'),
  pinch('Prise', 'Prise'),
  clove('Zehe', 'Knoblauchzehe'),
  slice('Scheibe', 'Scheibe'),
  bunch('Bund', 'Bund'),

  teaspoon('TL', 'Teelöffel'),
  tablespoon('EL', 'Esslöffel'),
  cup('Tasse', 'Tasse'),
  drop('Tropfen', 'Tropfen'),

  packet('Pck', 'Packung'),
  can('Dose', 'Dose'),
  bottle('Flasche', 'Flasche'),
  bag('Beutel', 'Beutel'),
  jar('Glas', 'Glas');

  final String abbreviation; 
  final String displayName;   // Full name in German

  const Unit(this.abbreviation, this.displayName);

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
