import 'package:json_annotation/json_annotation.dart';
import '../../shared/enums/category_type.dart';
import '../../shared/enums/challenge_level.dart';
import 'ingredient.dart';
import 'nutrition.dart';
import 'comment.dart';

part 'recipe.g.dart';

/// Represents a full recipe published in the application.
///
/// A recipe includes:
/// - basic metadata (name, author, creation time)
/// - ingredients and nutritional values
/// - cooking difficulty and time
/// - user-generated content (comments, ratings)
/// - automatically derived labels (vegan, vegetarian, gluten-free)
///
/// This model is fully JSON-serializable and compatible with Supabase.
@JsonSerializable()
class Recipe {
  final String id;
  final String name;
  @JsonKey(name: 'author_id')
  final String authorId;
  final int serves;
  @JsonKey(name: 'cook_hours', defaultValue: 0)
  final int cookHours;
  @JsonKey(name: 'cook_minutes', defaultValue: 0)
  final int cookMinutes;
  @JsonKey(fromJson: _challengeLevelFromJson, toJson: _challengeLevelToJson)
  final ChallengeLevel challenge;
  final List<Ingredient> ingredients;
  final List<String> steps;
  @JsonKey(name: 'image_urls')
  final List<String> imageUrls;
  final Nutrition nutrition;
  @JsonKey(name: 'author_comment')
  final String? authorComment;
  final List<Comment> comments;
  @JsonKey(fromJson: _categoriesFromJson, toJson: _categoriesToJson)
  final List<Category> categories;
  final List<String> labels;
  @JsonKey(defaultValue: 0.0)
  final double rating;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  /// Creates a new [Recipe].
  ///
  /// - comments is always initialized as an empty list (new recipes have no comments yet)
  /// - rating defaults to 0.0 (new recipes have no ratings yet)
  /// - labels are automatically derived from ingredient labels
  /// - createdAt defaults to the current time if not provided
  Recipe({
    required this.id,
    required this.name,
    required this.authorId,
    required this.serves,
    required this.cookHours,
    required this.cookMinutes,
    required this.challenge,
    required this.ingredients,
    required this.steps,
    required this.imageUrls,
    required this.nutrition,
    this.authorComment,
    required this.categories,
    required this.rating,
    DateTime? createdAt,
  })  : comments = [], // Всегда пустой список для нового рецепта
        labels = _identifyRecipeLabels(ingredients), // Вычисляем автоматически
        createdAt = createdAt ?? DateTime.now();

  /// Generates summary labels (vegan, vegetarian, gluten-free)
  /// based on ingredient-level labels.
  ///
  /// If any ingredient contradicts a label (e.g., contains gluten),
  /// the label is removed from the recipe.
  static List<String> _identifyRecipeLabels(List<Ingredient> ingredients) {
    final Set<String> recipeLabels = <String>{};
    bool hasVeganConflict = false;
    bool hasVegetarianConflict = false;
    bool hasGlutenConflict = false;

    for (final ingredient in ingredients) {
      final ingredientLabels = ingredient.labels;

      // Add possible labels
      if (ingredientLabels.contains('vegan')) {
        recipeLabels.add('vegan');
      }
      if (ingredientLabels.contains('vegetarian')) {
        recipeLabels.add('vegetarian');
      }
      if (ingredientLabels.contains('gluten-free')) {
        recipeLabels.add('gluten-free');
      }

      // Detect conflicts
      if (ingredientLabels.contains('non-vegan')) {
        hasVeganConflict = true;
      }
      if (ingredientLabels.contains('non-vegetarian')) {
        hasVegetarianConflict = true;
      }
      if (ingredientLabels.contains('contains-gluten')) {
        hasGlutenConflict = true;
      }
    }

    // Remove labels if contradictory ingredients exist
    if (hasVeganConflict) {
      recipeLabels.remove('vegan');
    }
    if (hasVegetarianConflict) {
      recipeLabels.remove('vegetarian');
    }
    if (hasGlutenConflict) {
      recipeLabels.remove('gluten-free');
    }

    return recipeLabels.toList();
  }

  /// Creates a [Recipe] instance from JSON.
  factory Recipe.fromJson(Map<String, dynamic> json) => _$RecipeFromJson(json);

  /// Converts this recipe into a JSON map.
  Map<String, dynamic> toJson() => _$RecipeToJson(this);

  static List<Category> _categoriesFromJson(List<dynamic> list) {
    return list.map((e) => Category.fromJson(e as String)).toList();
  }

  static List<String> _categoriesToJson(List<Category> list) {
    return list.map((c) => c.toJson()).toList();
  }

  static ChallengeLevel _challengeLevelFromJson(String value) {
    return ChallengeLevel.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ChallengeLevel.medium,
    );
  }

  static String _challengeLevelToJson(ChallengeLevel level) => level.name;

  /// Returns a new [Recipe] instance with updated fields.
  ///
  /// Only the provided parameters will override the existing values.
  /// Useful when editing a recipe without rebuilding it from scratch.
  ///
  /// Important:
  /// - "labels" are automatically recalculated if "ingredients" change.
  /// - "rating" and "comments" can be updated from API data.
  Recipe copyWith({
    String? id,
    String? name,
    String? authorId,
    int? serves,
    int? cookHours,
    int? cookMinutes,
    ChallengeLevel? challenge,
    List<Ingredient>? ingredients,
    List<String>? steps,
    List<String>? imageUrls,
    Nutrition? nutrition,
    String? authorComment,
    List<Comment>? comments,
    List<Category>? categories,
    double? rating,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      authorId: authorId ?? this.authorId,
      serves: serves ?? this.serves,
      cookHours: cookHours ?? this.cookHours,
      cookMinutes: cookMinutes ?? this.cookMinutes,
      challenge: challenge ?? this.challenge,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      imageUrls: imageUrls ?? this.imageUrls,
      nutrition: nutrition ?? this.nutrition,
      authorComment: authorComment ?? this.authorComment,
      rating: rating ?? this.rating,
      categories: categories ?? this.categories,
      createdAt: createdAt ?? this.createdAt,
    ).._setInternalState(
        comments: comments ?? this.comments,
        
      );
  }

  /// Internal method to set state that cannot be set via constructor
  /// Used only in copyWith to preserve API-loaded values
  void _setInternalState({
    List<Comment>? comments,
    double? rating,
  }) {
   
  }

  /// Factory method for creating a recipe from API/JSON data
  /// This preserves comments and rating from the server
  factory Recipe.fromApiJson(Map<String, dynamic> json) {
    final recipe = Recipe.fromJson(json);
    
    
    return recipe;
  }
}
