import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/comment.dart';
import '../../../models/user.dart';
import '../services/comment_service.dart';
import '../../../shared/widgets/rating_stars.dart';
import '../../../shared/auth_helper.dart';
import 'comment_length_counter.dart';

/// A comprehensive comments and rating section for recipe pages.
///
/// This widget provides a complete commenting system including:
/// - Display of existing comments with threaded replies
/// - User ratings with star ratings
/// - Like functionality for comments
/// - Reply system for threaded discussions
/// - Comment editing and deletion (for comment authors)
/// - New comment/rating submission
/// - Load more functionality for comments
/// - Authentication-gated actions
///
/// The component is responsive and follows the application's theme.
/// Comments are displayed in a hierarchical structure with root comments
/// and nested replies, limited to 3 visible replies per root comment initially.
class RecipeComments extends ConsumerStatefulWidget {
  /// The unique identifier of the recipe these comments belong to.
  ///
  /// This ID is used to fetch and associate comments with the specific recipe.
  final String recipeId;

  /// The currently authenticated user.
  ///
  /// Used to determine:
  /// - Comment authorship
  /// - Like status for comments
  /// - Permission to edit/delete comments
  /// - Authentication for new comments
  final AppUser currentUser;

  /// Initial comments to display without needing to fetch.
  ///
  /// If provided, these comments will be used initially. If empty,
  /// comments will be fetched from the comment service.
  final List<Comment> initialComments;

  /// Optional callback triggered when comments are updated.
  ///
  /// This is called after operations that modify comments (add, edit, delete)
  /// with the updated list of all comments for the recipe.
  final void Function(List<Comment>)? onCommentsUpdated;

  /// Creates a [RecipeComments] widget.
  ///
  /// The [recipeId] and [currentUser] parameters are required.
  /// The [initialComments] defaults to an empty list.
  /// The [onCommentsUpdated] callback is optional.
  /// The [key] parameter is forwarded to the superclass constructor.
  const RecipeComments({
    super.key,
    required this.recipeId,
    required this.currentUser,
    this.initialComments = const [],
    this.onCommentsUpdated,
  });

  @override
  ConsumerState<RecipeComments> createState() => _RecipeCommentsState();
}

/// The state class for [RecipeComments].
///
/// Manages the state of the comments section including:
/// - Loading and displaying comments
/// - Handling user interactions (likes, replies, edits, deletes)
/// - Managing the comment submission form
/// - Pagination of root comments
/// - Authentication state for user actions
class _RecipeCommentsState extends ConsumerState<RecipeComments> {
  // Service for performing comment-related operations.
  final CommentService commentService = CommentService();
  static const int maxCommentLength = 500;
  /// List of all comments for the recipe, including replies.
  ///
  /// This includes both root-level comments and nested replies.
  /// The list is maintained locally and updated after operations.
  List<Comment> allComments = [];

  /// Loading state indicator.
  ///
  /// When `true`, displays a loading indicator.
  /// When `false`, displays the comment list.
  bool loading = true;

  /// Number of root comments currently visible.
  ///
  /// Implements "load more" functionality by controlling
  /// how many root comments are displayed. Initially set to 3.
  int visibleRootCount = 3;

  /// Current rating value for new reviews being composed.
  ///
  /// Tracks the star rating (0-5) selected by the user
  /// in the new comment form.
  double newRating = 0;

  /// Controller for the new comment text input field.
  ///
  /// Manages the text input for new comments/reviews.
  final TextEditingController textController = TextEditingController();

  @override
  void initState() {
    super.initState();
   
    // Use initial comments if provided, otherwise load from service
    if (widget.initialComments.isNotEmpty) {
      allComments = widget.initialComments;
      loading = false;
    } else {
      loadComments();
    }
  }

  /// Loads comments from the comment service.
  ///
  /// Fetches all comments for the current recipe and updates the
  /// [allComments] list. Shows error snackbar on failure.
  /// Updates [loading] state appropriately.
  Future<void> loadComments() async {
    setState(() => loading = true);

    try {
      allComments = await commentService.getRecipeComments(widget.recipeId);
    } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ein Fehler ist aufgetreten.'),
              backgroundColor: AppPalette.error,
            ),
          );
        }
      } finally {
      setState(() => loading = false);
    }
  }

  /// Returns a list of root-level comments (comments without a parent).
  ///
  /// Filters [allComments] to return only comments where [parentId] is null.
  /// These are the top-level comments that start new threads.
  List<Comment> get rootComments =>
      allComments.where((c) => c.parentId == null).toList();

  /// Returns replies for a specific parent comment.
  ///
  /// - [parentId]: The ID of the parent comment
  ///
  /// Returns a list of comments where [parentId] matches the given ID.
  List<Comment> repliesOf(String parentId) =>
      allComments.where((c) => c.parentId == parentId).toList();

  /// Converts a DateTime to a human-readable relative time string.
  /// Returns a localized relative time string.
  String timeAgo(DateTime dt) {
    final local = dt.toLocal();  
    final diff = DateTime.now().difference(local);

    if (diff.isNegative) return "gerade eben";

    if (diff.inMinutes < 60) return "vor ${diff.inMinutes} Minuten";
    if (diff.inHours < 24) return "vor ${diff.inHours} Stunden";
    if (diff.inDays < 7) return "vor ${diff.inDays} Tagen";
    return "vor ${diff.inDays ~/ 7} Wochen";
  }
  
  /// Checks if the current user has liked a specific comment.
  ///
  /// - [c]: The comment to check
  ///
  /// Returns `true` if the current user's ID is in the comment's [likedBy] list.
  bool isLikedByCurrentUser(Comment c) {
    return c.likedBy.contains(widget.currentUser.id);
  }

  /// Checks if the current user is the author of a comment.
  ///
  /// Used to determine if edit/delete actions should be shown.
  ///
  /// - [c]: The comment to check
  ///
  /// Returns `true` if the current user's ID matches the comment's [authorId].
  bool isAuthor(Comment c) {
    return c.authorId == widget.currentUser.id;
  }

  /// Opens a dialog for editing an existing comment.
  ///
  /// Shows a text field pre-filled with the current comment text.
  /// On save, updates the comment via the comment service and reloads comments.
  ///
  /// - [c]: The comment to edit
  void _openEditDialog(Comment c) {
  final controller = TextEditingController(text: c.text);
  showDialog(
    context: context,
    builder: (context) => StatefulBuilder( 
      builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text("Kommentar bearbeiten"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                maxLines: 4,
                maxLength: maxCommentLength,
                onChanged: (_) => setDialogState(() {}),
                decoration: const InputDecoration(counterText: ""),
              ),
              CommentLengthCounter(
                currentLength: controller.text.length,
                maxLength: maxCommentLength,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Abbrechen"),
            ),
            ElevatedButton(
              onPressed: controller.text.trim().isEmpty ? null : () async {
                final updated = c.copyWith(text: controller.text.trim());
                await commentService.updateComment(updated);
                await loadComments();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text("Speichern"),
            ),
          ],
        );
      },
    ),
  );
}

  /// Opens a confirmation dialog for deleting a comment.
  ///
  /// Shows a confirmation dialog before deleting.
  /// On confirmation, deletes the comment via the comment service,
  /// updates the local comments list, and triggers the [onCommentsUpdated] callback.
  ///
  /// - [c]: The comment to delete
  void _confirmDelete(Comment c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Kommentar löschen"),
        content: const Text("Möchtest du diesen Kommentar wirklich löschen?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Abbrechen"),
          ),
          OutlinedButton(
            onPressed: ()  {
              () async {
                await commentService.deleteComment(c.id);
                allComments = await commentService.getRecipeComments(widget.recipeId);
                if (widget.onCommentsUpdated != null) {
                  widget.onCommentsUpdated!(allComments);
                }
                setState(() {});
                if (!mounted) return;
                Navigator.pop(context);
              }();
            },
            child: const Text("Löschen"),
          ),
        ],
      ),
    );
  }

  /// Toggles the like status of a comment for the current user.
  ///
  /// Requires authentication. Updates the comment's like count and
  /// the list of users who liked it. Shows error snackbar on failure.
  ///
  /// [c] The comment to like/unlike
  Future<void> toggleLike(Comment c) async {
    if (!(await AuthHelper.ensureLoggedIn(context, ref))) return;
    final userId = widget.currentUser.id;

    final isLiked = c.likedBy.contains(userId);

    final updated = c.copyWith(
      likedBy: isLiked
          ? (List.of(c.likedBy)..remove(userId))
          : (List.of(c.likedBy)..add(userId)),
      likes: isLiked ? c.likes - 1 : c.likes + 1,
    );

    try {
      await commentService.updateComment(updated);

      final index = allComments.indexWhere((x) => x.id == c.id);
      allComments[index] = updated;

      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ein Fehler ist aufgetreten.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Sends a reply to a parent comment.
  ///
  /// Creates a new comment with the given text as a reply to the parent.
  /// Requires authentication. Reloads all comments after successful submission.
  /// Shows error snackbar on failure.
  ///
  /// - [parent]: The parent comment being replied to
  /// - [text]: The reply text
  Future<void> sendReply(Comment parent, String text) async {
    try {
      final newComment = Comment.create(
        recipeId: widget.recipeId,
        author: widget.currentUser,
        text: text,
        parentId: parent.id,
        rating: null,
      );

      await commentService.addComment(newComment);
      await loadComments(); // Reload all comments
    } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ein Fehler ist aufgetreten.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } 
  }

  /// Submits a new review (root-level comment with rating).
  ///
  /// Validates that both rating and text are provided.
  /// Requires authentication. Creates a new comment, adds it to the service,
  /// updates the local list, and shows success/error feedback.
  Future<void> sendNewReview() async {
    if (!(await AuthHelper.ensureLoggedIn(context, ref))) return;
    final text = textController.text.trim();
    
    if (newRating == 0 || text.isEmpty) {
      return;
    }

    try {
      // Create a comment
      final newComment = Comment.create(
        recipeId: widget.recipeId,
        author: widget.currentUser,
        text: text,
        rating: newRating,
        parentId: null,
      );

      // Add through the service
      final savedComment = await commentService.addComment(newComment);
      
      // update local list
      setState(() {
        allComments = [savedComment, ...allComments];
        newRating = 0;
        textController.clear();
      });

      // show a successful message
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bewertung erfolgreich gespeichert!'),
          backgroundColor: AppPalette.success,
        ),
      );

    } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ein Fehler ist aufgetreten.'),
              backgroundColor: AppPalette.error,
            ),
          );
        }
      } 
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        const SizedBox(height: 40),
        const Text(
          "Schon mal gemacht?",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          "Teilt euer Feedback.",
          style: TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 20),

        // Orange line
        Container(height: 6, color: AppPalette.primary),

        const SizedBox(height: 20),

        // Kommentare title 
        Text(
          "Kommentare (${rootComments.length})",
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Container(height: 1, color: AppPalette.grey300),

        const SizedBox(height: 20),

        if (loading)
          const Center(child: CircularProgressIndicator())
        else
          ..._buildCommentList(),

        const SizedBox(height: 40),

        // New review/rating section
        const Text(
          "Hinterlass eine Bewertung",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          "Rezept bewerten",
          style: TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 16),

        // Rating stars for new review
        AppRating(
          rating: newRating,
          size: 34,
          readOnly: false,
          allowHalf: false,
          onChanged: (v) => setState(() => newRating = v),
        ),

        const SizedBox(height: 20),

        // Comment text input
        TextField(
          controller: textController,
          maxLength: maxCommentLength,
          onChanged: (_) => setState(() {}),
          readOnly: widget.currentUser.id.isEmpty, 
            onTap: ()  {
              if (widget.currentUser.id.isEmpty) {
                 AuthHelper.ensureLoggedIn(context, ref);
              }
            },
            maxLines: 4,
            decoration: InputDecoration(
              counterText: "",
              hintText: "Kommentar…",
              filled: true,
              fillColor: isDarkTheme? AppPalette.grey800 : AppPalette.grey50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: CommentLengthCounter(
            currentLength: textController.text.length,
            maxLength: maxCommentLength,
          ),
        ),

        const SizedBox(height: 16),

        // Submit button
        SizedBox(
          width: 200,
          height: 45,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.primary,
              foregroundColor: AppPalette.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              sendNewReview();
            },
            child: const Text(
              "Bewerten",
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),

        const SizedBox(height: 50),
      ],
    );
  }

  /// Builds the list of comment widgets to display.
  ///
  /// Creates a hierarchical list of comments showing:
  /// - Root comments up to [visibleRootCount]
  /// - Up to 3 replies per root comment
  /// - "Load more replies" button if there are more than 3 replies
  /// - "Load more comments" button if there are more root comments
  ///
  /// Returns a list of [Widget] objects representing the comment hierarchy.
  List<Widget> _buildCommentList() {
    final list = <Widget>[];

    final roots = rootComments.take(visibleRootCount).toList();

    for (final c in roots) {
      list.add(_buildSingleComment(c, isReply: false));

      final rep = repliesOf(c.id);
      for (final r in rep.take(3)) {
        list.add(_buildSingleComment(r, isReply: true));
      }

      if (repliesOf(c.id).length > 3) {
        list.add(
          Padding(
            padding: const EdgeInsets.only(left: 60),
            child: TextButton(
              onPressed: () {},
              child: const Text("mehr laden"),
            ),
          ),
        );
      }

      list.add(const SizedBox(height: 20));
    }

    if (visibleRootCount < rootComments.length) { 
      list.add(
        TextButton(
          onPressed: () {
            setState(() {
              visibleRootCount += 3;
            });
          },
          child: const Text("mehr laden"),
        ),
      );

    }
    return list;
  }

   /// Builds a single comment widget.
  ///
  /// Creates a visual representation of a comment including:
  /// - Author avatar and name
  /// - Rating stars (if applicable)
  /// - Relative timestamp
  /// - Comment text
  /// - Like and reply counts
  /// - Action buttons (edit/delete for authors, reply for authenticated users)
  ///
  /// - [c]: The comment to display
  /// - [isReply]: Whether this comment is a reply (affects indentation)
  ///
  /// Returns a [Widget] representing the comment.
  Widget _buildSingleComment(Comment c, {required bool isReply}) {
    final liked = isLikedByCurrentUser(c);

    return Padding(
      padding: EdgeInsets.only(left: isReply ? 60 : 0, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row with avatar, name, rating, timestamp, and actions
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(c.authorAvatarUrl),
                radius: 18,
              ),

              const SizedBox(width: 12),

              // Author info and timestamp
              Expanded(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        c.authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      // Rating stars for rated comments
                      if (c.rating != null) ...[
                        const SizedBox(width: 8),
                        AppRating(
                          rating: c.rating!,
                          size: 16,
                          readOnly: true,
                          allowHalf: false,
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 2),

                  // Relative timestamp
                  Text(
                    timeAgo(c.createdAt),
                    style: TextStyle(
                      color: AppPalette.grey600,
                      fontSize: 13,
                    ),
                  ),
                ],
               ),
              ),

              //  edit/delete buttons for comment authors
              if (isAuthor(c)) ...[
                IconButton(
                  icon:  Icon(Icons.edit, size: 18, color: AppPalette.grey400),
                  onPressed: () => _openEditDialog(c),
                ),
                IconButton(
                  icon: Icon(Icons.delete, size: 18, color: AppPalette.grey400),
                  onPressed: () => _confirmDelete(c),
                ),
              ],
            ],
          ),

          const SizedBox(height: 8),

          // Comment text
          Text(
            c.text,
            style: const TextStyle(fontSize: 16),
          ),

          const SizedBox(height: 8),

          // Action bar (likes, replies, reply button)
          Row(
            children: [
              // Likes
              InkWell(
                onTap: () {
                  toggleLike(c);
                },
                child: Row(
                  children: [
                    Text(c.likes.toString()),
                    const SizedBox(width: 4),
                    Icon(
                      liked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
                      size: 18,
                      color: liked ? AppPalette.primary : AppPalette.grey400,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 20),

              // Reply count (only for root comments)
              if (!isReply) ...[
                InkWell(
                  onTap: ()  {
                    () async {
                      if (!(await AuthHelper.ensureLoggedIn(context, ref))) return;
                      _openReplyDialog(c); 
                    }();  
                  },
                  child: Row(
                    children: [
                      Text(repliesOf(c.id).length.toString()),
                      const SizedBox(width: 4),
                      const Icon(Icons.comment_outlined, size: 18),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
              ],

              const Spacer(),

              // Reply button (only for root comments)
              if (!isReply)
                TextButton(
                  onPressed: ()  {
                    () async {
                      if (!(await AuthHelper.ensureLoggedIn(context, ref))) return;
                      if (!context.mounted) return;
                      _openReplyDialog(c);
                    }();
                  },
                  child: const Text("Antworten"),
                ),
            ],
          )
        ],
      ),
    );
  }

  /// Opens a dialog for replying to a comment.
  ///
  /// Shows a text input dialog for composing a reply.
  /// On submission, calls [sendReply] with the entered text.
  ///
  /// - [parent]: The parent comment being replied to
  void _openReplyDialog(Comment parent) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final currentLength = controller.text.length;
          final canSend = controller.text.trim().isNotEmpty && currentLength <= maxCommentLength;
        
          return AlertDialog(
            title: const Text("Antworten"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  maxLines: 4,
                  maxLength: maxCommentLength,
                  autofocus: true,
                  onChanged: (_) => setDialogState(() {}),
                  decoration: const InputDecoration(
                    hintText: "Antwort schreiben…",
                    counterText: "",
                  ),
                ),
                const SizedBox(height: 8),
                    CommentLengthCounter(
                      currentLength: currentLength,
                      maxLength: maxCommentLength,
                    ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Abbrechen"),
              ),
              ElevatedButton(
                onPressed: canSend ? () async {
                  await sendReply(parent, controller.text.trim());
                  if (context.mounted) Navigator.pop(context);
                } : null,
                child: const Text("Senden"),
              )
            ],
          );
        },
      ),
    );
  }
}

