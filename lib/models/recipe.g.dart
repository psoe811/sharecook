// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Recipe _$RecipeFromJson(Map<String, dynamic> json) => Recipe(
  id: json['id'] as String,
  name: json['name'] as String,
  authorId: json['author_id'] as String,
  serves: (json['serves'] as num).toInt(),
  cookHours: (json['cook_hours'] as num?)?.toInt() ?? 0,
  cookMinutes: (json['cook_minutes'] as num?)?.toInt() ?? 0,
  challenge: Recipe._challengeLevelFromJson(json['challenge'] as String),
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
      .toList(),
  steps: (json['steps'] as List<dynamic>).map((e) => e as String).toList(),
  imageUrls: (json['image_urls'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  nutrition: json['nutrition'] == null
      ? null
      : Nutrition.fromJson(json['nutrition'] as Map<String, dynamic>),
  authorComment: json['author_comment'] as String?,
  categories: Recipe._categoriesFromJson(json['categories'] as List),
  rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$RecipeToJson(Recipe instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'author_id': instance.authorId,
  'serves': instance.serves,
  'cook_hours': instance.cookHours,
  'cook_minutes': instance.cookMinutes,
  'challenge': Recipe._challengeLevelToJson(instance.challenge),
  'ingredients': instance.ingredients,
  'steps': instance.steps,
  'image_urls': instance.imageUrls,
  'nutrition': instance.nutrition,
  'author_comment': instance.authorComment,
  'categories': Recipe._categoriesToJson(instance.categories),
  'rating': instance.rating,
  'created_at': instance.createdAt.toIso8601String(),
};
