import 'package:json_annotation/json_annotation.dart';
import '../../shared/enums/unit.dart';

part 'ingredient.g.dart';

/// Represents a single ingredient used inside a recipe.
///
/// This model is fully JSON-serializable and compatible with Supabase.
@JsonSerializable()
class Ingredient {
  final String id;
  final String name;
  final double amount;

  @JsonKey(
    fromJson: _unitFromJson,
    toJson: _unitToJson,
  )
  final Unit unit;

  final List<String> labels;

  Ingredient({
    required this.id,
    required this.name,
    required this.amount,
    required this.unit,
    required this.labels,
  });

  /// Creates an [Ingredient] instance from a JSON map.
  factory Ingredient.fromJson(Map<String, dynamic> json) =>
      _$IngredientFromJson(json);

  /// Converts this ingredient into a JSON map.
  Map<String, dynamic> toJson() => _$IngredientToJson(this);

  // JSON Converters for Unit
  static Unit _unitFromJson(String unitString) {
    return Unit.fromString(unitString) ?? Unit.gram;
  }

  static String _unitToJson(Unit unit) {
    return unit.abbreviation;
  }

  /// Creates a new ingredient with modified fields.
  ///
  /// All unspecified fields will keep their previous values.
  Ingredient copyWith({
    String? id,
    String? name,
    double? amount,
    Unit? unit,
    List<String>? labels,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      labels: labels ?? this.labels,
    );
  }

  /// A readable debug representation.
  @override
  String toString() =>
      'Ingredient(id: $id, name: $name, amount: $amount $unit, labels: $labels)';
}
