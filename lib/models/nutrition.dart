import 'package:json_annotation/json_annotation.dart';

part 'nutrition.g.dart';

/// Represents the nutritional values of a recipe or product.
///
/// All values are given **per 100g** unless specified otherwise.
/// This model is fully JSON-serializable and compatible with Supabase.
@JsonSerializable()
class Nutrition {
  final double energy;
  final double fat;
  final double saturatedFat;
  final double carbohydrates;
  final double sugar;
  final double protein;
  final double salt;

  Nutrition({
    required this.energy,
    required this.fat,
    required this.saturatedFat,
    required this.carbohydrates,
    required this.sugar,
    required this.protein,
    required this.salt,
  });

    /// Returns a zero-filled nutrition object.
  static Nutrition zero() {
    return Nutrition(
      energy: 0,
      fat: 0,
      saturatedFat: 0,
      carbohydrates: 0,
      sugar: 0,
      protein: 0,
      salt: 0,
    );
  }


  /// Creates a [Nutrition] instance from a JSON map.
  factory Nutrition.fromJson(Map<String, dynamic> json) =>
      _$NutritionFromJson(json);

  /// Converts this object to a JSON map.
  Map<String, dynamic> toJson() => _$NutritionToJson(this);

  /// Creates a new [Nutrition] object with updated fields.
  ///
  /// Any field not provided will keep its previous value.
  Nutrition copyWith({
    double? energy,
    double? fat,
    double? saturatedFat,
    double? carbohydrates,
    double? sugar,
    double? protein,
    double? salt,
  }) {
    return Nutrition(
      energy: energy ?? this.energy,
      fat: fat ?? this.fat,
      saturatedFat: saturatedFat ?? this.saturatedFat,
      carbohydrates: carbohydrates ?? this.carbohydrates,
      sugar: sugar ?? this.sugar,
      protein: protein ?? this.protein,
      salt: salt ?? this.salt,
    );
  }

  /// A readable debug representation.
  @override
  String toString() =>
      'Nutrition(energy: $energy kcal, fat: $fat g, saturatedFat: $saturatedFat g, '
      'carbs: $carbohydrates g, sugar: $sugar g, protein: $protein g, salt: $salt g)';
}
