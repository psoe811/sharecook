// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Nutrition _$NutritionFromJson(Map<String, dynamic> json) => Nutrition(
  energy: (json['energy'] as num).toDouble(),
  fat: (json['fat'] as num).toDouble(),
  saturatedFat: (json['saturatedFat'] as num).toDouble(),
  carbohydrates: (json['carbohydrates'] as num).toDouble(),
  sugar: (json['sugar'] as num).toDouble(),
  protein: (json['protein'] as num).toDouble(),
  salt: (json['salt'] as num).toDouble(),
);

Map<String, dynamic> _$NutritionToJson(Nutrition instance) => <String, dynamic>{
  'energy': instance.energy,
  'fat': instance.fat,
  'saturatedFat': instance.saturatedFat,
  'carbohydrates': instance.carbohydrates,
  'sugar': instance.sugar,
  'protein': instance.protein,
  'salt': instance.salt,
};
