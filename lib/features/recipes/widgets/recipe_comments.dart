import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:sharecook/shared/constants.dart';
import '../../../data/models/comment.dart';
import '../../../data/models/user.dart';
import '../services/comment_service.dart';

class RecipeComments extends StatefulWidget {
  final String recipeId;
  final AppUser currentUser;
  final List<Comment> initialComments;

  const RecipeComments({
    super.key,
    required this.recipeId,
    required this.currentUser,
    this.initialComments = const [],
  });

  @override
  State<RecipeComments> createState() => _RecipeCommentsState();
}

class _RecipeCommentsState extends State<RecipeComments> {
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
    } catch (e, st) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ein Fehler ist aufgetreten.'),
              backgroundColor: Colors.red,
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

  Future<void> addLike(Comment c) async {
    try {
      final updated = c.copyWith(likes: c.likes + 1);
      await commentService.updateComment(updated);
      
      final index = allComments.indexWhere((x) => x.id == c.id);
      allComments[index] = updated;
      setState(() {});
    } catch (e, st) {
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
      await loadComments(); // Перезагружаем все комментарии
    } catch (e, st) {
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
    final text = textController.text.trim();
    
    if (newRating == 0 || text.isEmpty) {
      // Можно показать сообщение об ошибке
      return;
    }

    try {
      // 1. Создаем комментарий
      final newComment = Comment.create(
        recipeId: widget.recipeId,
        author: widget.currentUser,
        text: text,
        rating: newRating,
        parentId: null,
      );

      // 2. Добавляем через сервис
      final savedComment = await commentService.addComment(newComment);
      
      // 3. Обновляем локальный список (опционально - можно просто перезагрузить)
      setState(() {
        allComments = [savedComment, ...allComments];
        newRating = 0;
        textController.clear();
      });

      // 4. Показываем успешное сообщение
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bewertung erfolgreich gespeichert!'),
          backgroundColor: Colors.green,
        ),
      );

    } catch (e, st) {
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Header ---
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
        Container(height: 6, color: primaryOrange),

        const SizedBox(height: 20),

        // --- Kommentare title ---
        Text(
          "Kommentare (${rootComments.length})",
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Container(height: 1, color: Colors.grey.shade300),

        const SizedBox(height: 20),

        if (loading)
          const Center(child: CircularProgressIndicator())
        else
          ..._buildCommentList(),

        const SizedBox(height: 40),

        // --- Bewertung block ---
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

        RatingBar.builder(
          minRating: 1,
          itemSize: 34,
          allowHalfRating: false,
          ignoreGestures: false,
          itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.orange),
          onRatingUpdate: (v) => setState(() => newRating = v),
        ),

        const SizedBox(height: 20),

        TextField(
          controller: textController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: "Kommentar…",
            filled: true,
            fillColor: Colors.grey.shade200,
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
              backgroundColor: primaryOrange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: sendNewReview,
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

              Column(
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
                        Row(
                          children: List.generate(
                            c.rating!.toInt(),
                            (_) => const Icon(Icons.star,
                                size: 16, color: Colors.orange),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 2),

                  Text(
                    timeAgo(c.createdAt),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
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
                onTap: () => addLike(c),
                child: Row(
                  children: [
                    Text(c.likes.toString()),
                    const SizedBox(width: 4),
                    const Icon(Icons.thumb_up_alt_outlined, size: 18),
                  ],
                ),
              ),

              const SizedBox(width: 20),

              if (!isReply) ...[
                Text(repliesOf(c.id).length.toString()),
                const SizedBox(width: 4),
                const Icon(Icons.comment_outlined, size: 18),
                const SizedBox(width: 20),
              ],

              const Spacer(),

              if (!isReply)
                TextButton(
                  onPressed: () => _openReplyDialog(c),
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
            onPressed: () async {
              await sendReply(parent, controller.text.trim());
              Navigator.pop(context);
            },
            child: const Text("Senden"),
          )
        ],
      ),
    );
  }
}

