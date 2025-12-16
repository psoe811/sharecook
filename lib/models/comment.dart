import 'package:json_annotation/json_annotation.dart';
import 'user.dart';

part 'comment.g.dart';

// Represents a comment or a reply inside a recipe discussion.
//
// Supports:
// - Nested replies (only 1 level)
// - Likes
// - Timestamps
// - Author info
@JsonSerializable()
class Comment {
  final String id;

  // If null - this is a top-level comment.
  // If not null - this is a reply to another comment.
  @JsonKey(name: 'parent_id')
  final String? parentId;
  @JsonKey(name: 'recipe_id')
  final String recipeId;
  @JsonKey(name: 'author_id')
  final String authorId;
   @JsonKey(name: 'author_name')
  final String authorName;
   @JsonKey(name: 'author_avatar_url')
  final String authorAvatarUrl;
  final String text;

  // Rating only for top-level comments.
  final double? rating;

  // Number of likes this comment received.
  final int likes;
  
   // User IDs who liked this comment
  @JsonKey(name: 'liked_by')
  final List<String> likedBy;

  // How many replies this comment has (useful for pagination).
  @JsonKey(name: 'replies_count')
  final int repliesCount;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  Comment({
    required this.id,
    required this.recipeId,
    required this.parentId,
    required this.authorId,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.text,
    this.rating,
    this.likes = 0,
    this.likedBy = const [],
    this.repliesCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) =>
      _$CommentFromJson(json);

  Map<String, dynamic> toJson() => _$CommentToJson(this);

  // Factory used for creating a new comment.
  factory Comment.create({
    required String recipeId,
    required AppUser author,
    required String text,
    double? rating,
    String? parentId,
  }) {
    return Comment(
      id: '',
      recipeId: recipeId,
      parentId: parentId, 
      authorId: author.id,
      authorName: author.name,
      authorAvatarUrl: author.avatarUrl,
      text: text,
      rating: parentId == null ? rating : null,
      likes: 0,
      likedBy: const [],
      repliesCount: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Comment copyWith({
    String? text,
    double? rating,
    int? likes,
    List<String>? likedBy,
    int? repliesCount,
  }) {
    return Comment(
      id: id,
      recipeId: recipeId,
      parentId: parentId,
      authorId: authorId,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      text: text ?? this.text,
      rating: parentId == null ? (rating ?? this.rating) : null,
      likes: likes ?? this.likes,
      likedBy: likedBy ?? this.likedBy,
      repliesCount: repliesCount ?? this.repliesCount,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  // check if user liked this comment
  bool isLikedBy(String userId) {
    return likedBy.contains(userId);
  }

  static bool isValidText(String text) {
    return text.trim().isNotEmpty && text.length <= 500;
  }
}

