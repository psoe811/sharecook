import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/comment.dart';
import '../../../models/user.dart';
import '../services/comment_service.dart';
import '../../../shared/widgets/rating_stars.dart';
import '../../../shared/auth_helper.dart';

class RecipeComments extends ConsumerStatefulWidget {
  final String recipeId;
  final AppUser currentUser;
  final List<Comment> initialComments;

  final void Function(List<Comment>)? onCommentsUpdated;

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

class _RecipeCommentsState extends ConsumerState<RecipeComments> {
  final CommentService commentService = CommentService();
  
  List<Comment> allComments = [];
  bool loading = true;

  //  3 + load more
  int visibleRootCount = 3;

  double newRating = 0;

  final TextEditingController textController = TextEditingController();

  @override
  void initState() {
    super.initState();
   
    if (widget.initialComments.isNotEmpty) {
      allComments = widget.initialComments;
      loading = false;
    } else {
      loadComments();
    }
  }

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

  List<Comment> get rootComments =>
      allComments.where((c) => c.parentId == null).toList();

  List<Comment> repliesOf(String parentId) =>
      allComments.where((c) => c.parentId == parentId).toList();

  String timeAgo(DateTime dt) {
    final local = dt.toLocal();  
    final diff = DateTime.now().difference(local);

    if (diff.isNegative) return "gerade eben";

    if (diff.inMinutes < 60) return "vor ${diff.inMinutes} Minuten";
    if (diff.inHours < 24) return "vor ${diff.inHours} Stunden";
    if (diff.inDays < 7) return "vor ${diff.inDays} Tagen";
    return "vor ${diff.inDays ~/ 7} Wochen";
  }
  
  bool isLikedByCurrentUser(Comment c) {
    return c.likedBy.contains(widget.currentUser.id);
  }

  bool isAuthor(Comment c) {
    return c.authorId == widget.currentUser.id;
  }

  void _openEditDialog(Comment c) {
    final controller = TextEditingController(text: c.text);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Kommentar bearbeiten"),
        content: TextField(
          controller: controller,
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Abbrechen"),
          ),
          ElevatedButton(
            onPressed: ()  {
              () async {
                final updated = c.copyWith(text: controller.text.trim());
                await commentService.updateComment(updated);
                await loadComments();
                if (!mounted) return;
                Navigator.pop(context);
              }();
            },
            child: const Text("Speichern"),
          ),
        ],
      ),
    );
  }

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
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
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

        //  Bewertung block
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

        AppRating(
          rating: newRating,
          size: 34,
          readOnly: false,
          allowHalf: false,
          onChanged: (v) => setState(() => newRating = v),
        ),

        const SizedBox(height: 20),

        TextField(
          controller: textController,
          readOnly: widget.currentUser.id.isEmpty, 
            onTap: ()  {
              if (widget.currentUser.id.isEmpty) {
                 AuthHelper.ensureLoggedIn(context, ref);
              }
            },
            maxLines: 4,
            decoration: InputDecoration(
              hintText: "Kommentar…",
              filled: true,
              fillColor: isDarkTheme? AppPalette.grey800 : AppPalette.grey50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
        ),

        const SizedBox(height: 16),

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

  Widget _buildSingleComment(Comment c, {required bool isReply}) {
    final liked = isLikedByCurrentUser(c);

    return Padding(
      padding: EdgeInsets.only(left: isReply ? 60 : 0, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // row avatar + name + date
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(c.authorAvatarUrl),
                radius: 18,
              ),

              const SizedBox(width: 12),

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

              //  edit/delete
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

          Text(
            c.text,
            style: const TextStyle(fontSize: 16),
          ),

          const SizedBox(height: 8),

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

  void _openReplyDialog(Comment parent) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Antworten"),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: "Antwort schreiben…",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Abbrechen"),
          ),
          ElevatedButton(
            onPressed: ()  {
              () async {
                await sendReply(parent, controller.text.trim());
                if (!mounted) return;
                Navigator.pop(context);
              }();
            },
            child: const Text("Senden"),
          )
        ],
      ),
    );
  }
}

