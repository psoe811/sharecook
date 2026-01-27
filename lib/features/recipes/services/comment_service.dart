import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/comment.dart';
import 'package:flutter/material.dart';

/// Service responsible for handling recipe comments and ratings.
///
/// The [CommentService] manages all comment-related interactions with Supabase,
/// including:
/// - fetching comments and replies for a recipe
/// - adding, updating, and deleting comments
/// - calculating and updating the average recipe rating
///
/// Important behavior:
/// - Only top-level comments (without a parent) affect the recipe rating
/// - Replies do not influence the average rating
/// - Username and avatar URL are temporarily removed before insertion
///   and reattached locally to avoid unnecessary database joins
///
/// Data sources:
/// - `recipe_comments` table
/// - `recipe_comments_with_author` view (for author metadata)
///
/// This service is used by recipe detail pages and comment-related UI widgets.
class CommentService {
   final supabase = Supabase.instance.client;

  /// Get all comments for recipe (with answers)
  Future<List<Comment>> getRecipeComments(String recipeId) async {
    final response = await supabase
      .from('recipe_comments_with_author')
      .select()
      .eq('recipe_id', recipeId)
      .order('created_at', ascending: false); 
    
    return (response as List)
      .map((json) => Comment.fromJson(json))
      .toList();
  }

  /// Recalculates and updates the average rating of a recipe.
  ///
  /// Only top-level comments (without a parent) are considered.
  /// Replies are ignored to prevent rating manipulation.
  Future<void> updateRecipeAverageRating(String recipeId) async {
    try {
      /// Get all ratings for this recipe (top-level comments only)
      final response = await supabase
        .from('recipe_comments')
        .select('rating')
        .eq('recipe_id', recipeId)
        .filter('parent_id','is', null) 
        .not('rating', 'is', null);
      
      final ratings = (response as List)
        .map((c) {
          final rating = c['rating'];
          if (rating == null) return 0.0;
          return (rating as num).toDouble();
        })
        .where((r) => r > 0 && r <= 5)
        .toList();
      
      if (ratings.isEmpty) {
        await supabase
          .from('recipes')
          .update({'rating': 0.0})
          .eq('id', recipeId);
        return;
      }
      
      /// calculating the average
      final sum = ratings.reduce((a, b) => a + b);
      final average = sum / ratings.length;
      final rounded = double.parse(average.toStringAsFixed(1));
      
      /// Updating the recipe
      await supabase
        .from('recipes')
        .update({'rating': rounded})
        .eq('id', recipeId);
    
    } catch (e) {
      debugPrint('Error updating recipe average rating: $e');
    }
  }

  /// Get responses to a specific comment
  Future<List<Comment>> getCommentReplies(String parentCommentId) async {
    final response = await supabase
      .from('recipe_comments')
      .select()
      .eq('parent_id', parentCommentId)
      .order('created_at', ascending: true);
    
    return (response as List)
      .map((json) => Comment.fromJson(json))
      .toList();
  }

  ///  Add a new comment
  Future<Comment> addComment(Comment comment) async {
    final json = comment.toJson();
    
    /// We remove id so that Supabase generates its
    json.remove('id');
    /// Now also removing url and username, because they are no longer stored in the comment db table itself
    final avatarURL = json['avatar_url'];
    json.remove('avatar_url');
    final username = json['username'];
    json.remove('username');

    final response = await supabase
      .from('recipe_comments')
      .insert(json)
      .select()
      .single();
    
    /// Re-inserting the url and username to avoid a second db query
    response['avatar_url'] = avatarURL;
    response['username'] = username;
    final savedComment = Comment.fromJson(response);
  
  /// updating the average rating of the recipe
  if (comment.parentId == null && comment.rating != null) {
    await updateRecipeAverageRating(comment.recipeId);
  }
    
    return savedComment;
  }

  /// Update comment (text/rating)
  Future<Comment> updateComment(Comment comment) async {
    final json = comment.toJson();

    /// Now removing url and username, because they are no longer stored in the comment db table itself
    final avatarURL = json['avatar_url'];
    json.remove('avatar_url');
    final username = json['username'];
    json.remove('username');
    
    final response = await supabase
      .from('recipe_comments')
      .update(json)
      .eq('id', comment.id)
      .select()
      .single();
    
    /// Re-inserting the url and username to avoid a second db query
    response['avatar_url'] = avatarURL;
    response['username'] = username;
    final updatedComment = Comment.fromJson(response);
  
  /// updating the average rating of the recipe
  if (comment.parentId == null) {
    await updateRecipeAverageRating(comment.recipeId);
  }
  
  return updatedComment;
  }

  /// Delete comment
Future<void> deleteComment(String commentId) async {
  /// get the comment data
  final comment = await supabase
    .from('recipe_comments')
    .select('recipe_id, parent_id, rating')
    .eq('id', commentId)
    .single();
  
  final recipeId = comment['recipe_id'] as String;
  final parentId = comment['parent_id'] as String?;
  final rating = comment['rating'] as double?;
  
  /// Deleting a comment
  await supabase
    .from('recipe_comments')
    .delete()
    .eq('id', commentId);
  
  /// updating the average rating of the recipe
  if (parentId == null && rating != null) {
    await updateRecipeAverageRating(recipeId);
  }
}
  void renameEntry(Map map, String from, String to) {
    final temp = map[from];
    map.remove(from);
    map[to] = temp;
  }
}