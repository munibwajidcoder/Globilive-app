import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/model/short_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class CommentProvider extends ChangeNotifier {
  List<CommentModel> _comments = [];
  String? _currentShortId;

  List<CommentModel> get comments => _comments;

  int get totalComments {
    int count = _comments.length;
    for (var comment in _comments) {
      count += comment.replies.length;
    }
    return count;
  }

  Future<void> fetchComments(String shortId) async {
    _currentShortId = shortId;
    final doc = await FirebaseFirestore.instance.collection('globiliveShorts').doc(shortId).get();
    if (doc.exists) {
      final short = ShortModel.fromMap(doc.data()!);
      _comments = short.comments ?? [];
      notifyListeners();
    }
  }

  Future<void> addComment(BuildContext context, String commentText) async {
    if (_currentShortId == null) return;
    
    final user = context.read<UserManager>().currentUser!;
    final newComment = CommentModel(
      commentId: const Uuid().v4(),
      userId: user.userId!,
      userName: user.name ?? 'Unknown',
      userProfile: user.profilePicture ?? '',
      text: commentText,
      createdAt: DateTime.now(),
      likeCount: 0,
      isFavorited: false,
      replies: [],
    );

    _comments.insert(0, newComment);
    notifyListeners();

    await FirebaseFirestore.instance.collection('globiliveShorts').doc(_currentShortId).update({
      'comments': FieldValue.arrayUnion([newComment.toMap()])
    });
  }

  Future<void> addReply(BuildContext context, int commentIndex, String replyText) async {
    if (_currentShortId == null) return;
    
    final user = context.read<UserManager>().currentUser!;
    final newReply = ReplyModel(
      replyId: const Uuid().v4(),
      userId: user.userId!,
      userName: user.name ?? 'Unknown',
      userProfile: user.profilePicture ?? '',
      replyText: replyText,
      createdAt: DateTime.now(),
      likeCount: 0,
    );

    _comments[commentIndex].replies.add(newReply);
    notifyListeners();

    // To update a nested array, we usually have to read and write back or use specific paths if structured.
    // Since comments are an array of objects, we'll update the whole comments array.
    await FirebaseFirestore.instance.collection('globiliveShorts').doc(_currentShortId).update({
      'comments': _comments.map((c) => c.toMap()).toList()
    });
  }

  Future<void> toggleFavorite(int index) async {
    if (_currentShortId == null) return;
    
    _comments[index].isFavorited = !_comments[index].isFavorited;
    if (_comments[index].isFavorited) {
      _comments[index].likeCount += 1;
    } else if (_comments[index].likeCount > 0) {
      _comments[index].likeCount -= 1;
    }
    notifyListeners();

    await FirebaseFirestore.instance.collection('globiliveShorts').doc(_currentShortId).update({
      'comments': _comments.map((c) => c.toMap()).toList()
    });
  }
}
