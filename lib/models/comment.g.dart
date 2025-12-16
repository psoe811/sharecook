// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Comment _$CommentFromJson(Map<String, dynamic> json) => Comment(
  id: json['id'] as String,
  recipeId: json['recipe_id'] as String,
  parentId: json['parent_id'] as String?,
  authorId: json['author_id'] as String,
  authorName: json['author_name'] as String,
  authorAvatarUrl: json['author_avatar_url'] as String,
  text: json['text'] as String,
  rating: (json['rating'] as num?)?.toDouble(),
  likes: (json['likes'] as num?)?.toInt() ?? 0,
  likedBy:
      (json['liked_by'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  repliesCount: (json['replies_count'] as num?)?.toInt() ?? 0,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$CommentToJson(Comment instance) => <String, dynamic>{
  'id': instance.id,
  'parent_id': instance.parentId,
  'recipe_id': instance.recipeId,
  'author_id': instance.authorId,
  'author_name': instance.authorName,
  'author_avatar_url': instance.authorAvatarUrl,
  'text': instance.text,
  'rating': instance.rating,
  'likes': instance.likes,
  'liked_by': instance.likedBy,
  'replies_count': instance.repliesCount,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};
