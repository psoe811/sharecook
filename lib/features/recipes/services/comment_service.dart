import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/models/comment.dart';

class CommentService {
   final supabase = Supabase.instance.client;

  // Get all comments for recipe (with answers)
  Future<List<Comment>> getRecipeComments(String recipeId) async {
    final response = await supabase
      .from('recipe_comments')
      .select()
      .eq('recipe_id', recipeId)
      .order('created_at', ascending: false); 
    
    return (response as List)
      .map((json) => Comment.fromJson(json))
      .toList();
  }

  // Get responses to a specific comment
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

  // Add a new comment
  Future<Comment> addComment(Comment comment) async {
    final json = comment.toJson();
    
    // We remove id so that Supabase generates its
    json.remove('id');
    
    final response = await supabase
      .from('recipe_comments')
      .insert(json)
      .select()
      .single();
    
    return Comment.fromJson(response);
  }

  // Update comment (text/rating)
  Future<Comment> updateComment(Comment comment) async {
    final json = comment.toJson();
    
    final response = await supabase
      .from('recipe_comments')
      .update(json)
      .eq('id', comment.id)
      .select()
      .single();
    
    return Comment.fromJson(response);
  }

  // Delete comment
  Future<void> deleteComment(String commentId) async {
    await supabase
      .from('recipe_comments')
      .delete()
      .eq('id', commentId);
  }
}