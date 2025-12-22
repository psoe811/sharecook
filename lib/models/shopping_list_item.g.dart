// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_list_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShoppingListItem _$ShoppingListItemFromJson(Map<String, dynamic> json) =>
    ShoppingListItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      normalizedName: json['normalized_name'] as String,
      amountBase: (json['amount_base'] as num).toDouble(),
      unit: ShoppingListItem._unitFromJson(json['unit'] as String),
      isChecked: json['is_checked'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ShoppingListItemToJson(ShoppingListItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'name': instance.name,
      'normalized_name': instance.normalizedName,
      'amount_base': instance.amountBase,
      'unit': ShoppingListItem._unitToJson(instance.unit),
      'is_checked': instance.isChecked,
      'created_at': instance.createdAt.toIso8601String(),
    };
