import 'package:json_annotation/json_annotation.dart';
import '../shared/enums/unit.dart';
import '../shared/unit_converter.dart';
import '../shared/unit_display.dart';
import '../shared/number_utils.dart';


part 'shopping_list_item.g.dart';

/// Represents a single item in the shopping list.
///
/// A shopping list item is usually generated from a recipe ingredient,
/// but can also be added manually by the user.
///
/// It stores:
/// - a display name (e.g. "Tomatoes")
/// - an optional quantity and unit
/// - a checked/completed state for UI interaction
///
/// This model is JSON-serializable and used for persistence in Supabase.
@JsonSerializable()
class ShoppingListItem {
  final String id;

  @JsonKey(name: 'user_id')
  final String userId;

  final String name;

  @JsonKey(name: 'normalized_name')
  final String normalizedName;

  @JsonKey(name: 'amount_base')
  final double amountBase;


  @JsonKey(
    fromJson: _unitFromJson,
    toJson: _unitToJson,
  )
  final Unit unit;

  @JsonKey(name: 'is_checked', defaultValue: false)
  final bool isChecked;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  ShoppingListItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.normalizedName,
    required this.amountBase,
    required this.unit,
    required this.isChecked,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ShoppingListItem.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListItemFromJson(json);

  Map<String, dynamic> toJson() => _$ShoppingListItemToJson(this);

  ShoppingListItem copyWith({
    String? id,
    String? userId,
    String? name,
    String? normalizedName,
    double? amountBase,
    Unit? unit,
    bool? isChecked,
    DateTime? createdAt,
  }) {
    return ShoppingListItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      amountBase: amountBase ?? this.amountBase,
      unit: unit ?? this.unit,
      isChecked: isChecked ?? this.isChecked,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String normalizeName(String name) {
    return name.trim().toLowerCase();
  }

  static Unit _unitFromJson(String unitString) {
    return Unit.fromString(unitString) ?? Unit.gram;
  }

  static String _unitToJson(Unit unit) {
    return unit.abbreviation;
  }

  double get displayAmount {
    if ((unit == Unit.gram || unit == Unit.kilogram) && amountBase >= 1000) {
      return round1(amountBase / 1000); 
    }
    if ((unit == Unit.milliliter || unit == Unit.liter) && amountBase >= 1000) {
      return round1(amountBase / 1000);
    }
    return round1(amountBase);
  }

  Unit get displayUnit {
    if ((unit == Unit.gram || unit == Unit.kilogram) && amountBase >= 1000) return Unit.kilogram;
    if ((unit == Unit.milliliter || unit == Unit.liter) && amountBase >= 1000) return Unit.liter;
    return unit;
  }

  DisplayAmount get display {
  if (!unit.isConvertible) {
    return DisplayAmount(
      round1(fromBase(amountBase, unit)),
      unit,
    );
  }

  // "enlargement" logic
  final larger = unit.largerUnit;
    if (larger != null) {
      final valueInLarger = fromBase(amountBase, larger);
      if (valueInLarger >= 1) {
        return DisplayAmount(round1(valueInLarger), larger);
      }
    }

    // otherwise show in the original
    return DisplayAmount(
      round1(fromBase(amountBase, unit)),
      unit,
    );
  }

}
