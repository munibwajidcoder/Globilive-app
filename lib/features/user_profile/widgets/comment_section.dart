import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/user_profile/models/comment_model.dart';
import 'package:globilive/widgets/custom_textform_field.dart';

class CommentBottomSheet extends StatefulWidget {
  const CommentBottomSheet({super.key});

  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  String? _replyingTo;
  int? _expandedCommentIndex;

  void _toggleReplies(int index) {
    setState(() {
      _expandedCommentIndex = _expandedCommentIndex == index ? null : index;
    });
  }

  void _replyToUser(String userName) {
    setState(() {
      _replyingTo = userName;
      _commentController.text = "@$userName ";
    });
  }

  void _postReply(Comment comment) {
    if (_commentController.text.isNotEmpty && _replyingTo != null) {
      final newReply = Reply(
        name: "CurrentUser",
        profileImage: AppImages.profileDp,
        reply: _commentController.text,
        time: "Just now",
        likes: 0,
      );
      setState(() {
        comment.addReply(newReply);
        _replyingTo = null;
        _commentController.clear();
      });
    }
  }

  void _toggleCommentLike(Comment comment) {
    setState(() => comment.toggleLike());
  }

  void _toggleReplyLike(Reply reply) {
    setState(() => reply.toggleLike());
  }

  void _postComment() {
    if (_commentController.text.trim().isEmpty) return;

    final newComment = Comment(
      name: "CurrentUser",
      profileImage: AppImages.profileDp,
      comment: _commentController.text.trim(),
      time: "Just now",
      likes: 0,
      replies: [],
    );
    setState(() {
      comments.insert(0, newComment);
      _commentController.clear();
      _replyingTo = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme(context).background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              AppBar(
                automaticallyImplyLeading: false,
                iconTheme: IconThemeData(color: colorScheme(context).onPrimary),
                backgroundColor: colorScheme(context).primary,
                centerTitle: true,
                title: Text(
                  "Comments",
                  style: textTheme(context).titleSmall?.copyWith(
                    color: colorScheme(context).onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.close_sharp,
                      color: colorScheme(context).onPrimary,
                    ),
                  ),
                ],
              ),

              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: comments.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundImage: AssetImage(comment.profileImage),
                          ),
                          title: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "${comment.name} ",
                                  style: textTheme(context).bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: comment.comment,
                                  style: textTheme(context).bodySmall,
                                ),
                              ],
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    comment.time,
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    "${comment.likes} likes",
                                    style: textTheme(context).bodySmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textGrey,
                                        ),
                                  ),
                                  const SizedBox(width: 10),
                                  GestureDetector(
                                    onTap: () => _replyToUser(comment.name),
                                    child: Text(
                                      "Reply",
                                      style: textTheme(context).bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textGrey,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => _toggleReplies(index),
                                child: Text(
                                  _expandedCommentIndex == index
                                      ? "Hide Replies (${comment.replies.length})"
                                      : "View Replies (${comment.replies.length})",
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              comment.isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: comment.isLiked
                                  ? AppColors.appRed
                                  : Colors.black,
                            ),
                            onPressed: () => _toggleCommentLike(comment),
                          ),
                        ),
                        if (_expandedCommentIndex == index)
                          Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Column(
                              children: comment.replies.map((reply) {
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundImage: AssetImage(
                                      reply.profileImage,
                                    ),
                                  ),
                                  title: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "${reply.name} ",
                                          style: textTheme(context).bodySmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        TextSpan(
                                          text: reply.reply,
                                          style: textTheme(context).bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  subtitle: Row(
                                    children: [
                                      Text(
                                        reply.time,
                                        style: textTheme(context).bodySmall
                                            ?.copyWith(
                                              color: AppColors.textGrey,
                                            ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "${reply.likes} likes",
                                        style: textTheme(context).bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textGrey,
                                            ),
                                      ),
                                      const SizedBox(width: 10),
                                      GestureDetector(
                                        onTap: () => _replyToUser(reply.name),
                                        child: Text(
                                          "Reply",
                                          style: textTheme(context).bodySmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.textGrey,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: IconButton(
                                    icon: Icon(
                                      reply.isLiked
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: reply.isLiked
                                          ? AppColors.appRed
                                          : colorScheme(context).onSurface,
                                    ),
                                    onPressed: () => _toggleReplyLike(reply),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        const Divider(),
                      ],
                    );
                  },
                ),
              ),
              if (_replyingTo != null)
                Container(
                  color: AppColors.textGrey.withOpacity(0.2),
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Text("Replying to $_replyingTo"),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            _replyingTo = null;
                            _commentController.clear();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: mediaQuery.viewInsets.bottom,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: AssetImage(AppImages.profileDp),
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: CustomTextField(
                        controller: _commentController,
                        hintText: _replyingTo != null
                            ? "Replying to $_replyingTo"
                            : "Comment",
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: () {
                        if (_replyingTo != null) {
                          final comment = comments.firstWhere(
                            (c) => c.name == _replyingTo,
                            orElse: () => comments.first,
                          );
                          _postReply(comment);
                        } else {
                          _postComment();
                        }
                      },
                      child: Text(
                        "Post",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
