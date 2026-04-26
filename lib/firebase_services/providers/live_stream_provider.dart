import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/features/explore/models/stream_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/pk_invite_service.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'dart:async';

class LiveStreamProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'globiliveActiveStreams';
  String? currentStreamId;
  StreamType? currentStreamType;
  StreamSubscription? _inviteSubscription;
  final PkInviteService _inviteService = PkInviteService();

  Stream<List<StreamModel>> getStreams(StreamType type) {
    // Only show streams active in the last 2 minutes to ensure 'ghost' streams are removed automatically
    final activeCutoff = DateTime.now().subtract(const Duration(minutes: 2));

    return _firestore
        .collection(_collection)
        .where('type', isEqualTo: type.name)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.where((doc) {
        final lastActive = (doc.data()['lastActive'] as Timestamp?)?.toDate();
        return lastActive != null && lastActive.isAfter(activeCutoff);
      }).toList();
      
      docs.sort((a, b) {
        final aTime = (a.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        final bTime = (b.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        return bTime.compareTo(aTime);
      });
      return docs.map((doc) => StreamModel.fromMap(doc.data())).toList();
    });
  }

  /// Create a new stream
  Future<void> startStream({
    required String title,
    required StreamType type,
    String thumbnailUrl = '',
  }) async {
    final user = UserManager().currentUser;
    if (user == null) return;

    final streamId = _firestore.collection(_collection).doc().id;
    final stream = StreamModel(
      id: streamId,
      title: title,
      hostName: user.name ?? 'Unknown Host',
      hostId: user.userId ?? '',
      thumbnailUrl: thumbnailUrl.isEmpty ? (user.profilePicture ?? '') : thumbnailUrl,
      viewers: 0,
      likes: 0,
      type: type,
    );

    final data = stream.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    data['lastActive'] = FieldValue.serverTimestamp();

    try {
      await _firestore.collection(_collection).doc(streamId).set(data);
      currentStreamId = streamId;
      currentStreamType = type;
      debugPrint("🚀 Stream successfully created in Firestore: $streamId");
    } catch (e) {
      debugPrint("❌ Error creating stream in Firestore: $e");
      rethrow;
    }
    
    // Background cleanup of very old streams (e.g. > 1 hour)
    _cleanupOldStreams();
    
    notifyListeners();
  }

  Future<void> _cleanupOldStreams() async {
    final oldCutoff = DateTime.now().subtract(const Duration(hours: 1));
    final snapshot = await _firestore
        .collection(_collection)
        .where('lastActive', isLessThan: oldCutoff)
        .get();
    
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  /// End a stream
  Future<void> endStream(String streamId) async {
    await _firestore.collection(_collection).doc(streamId).delete();
  }

  /// Update stream thumbnail
  Future<void> updateStreamThumbnail(String streamId, String url) async {
    await _firestore.collection(_collection).doc(streamId).update({
      'thumbnailUrl': url,
    });
  }

  /// End current user's stream (if any)
  Future<void> endMyStream() async {
    final user = UserManager().currentUser;
    if (user == null) {
      debugPrint("⚠️ Cannot end stream: No current user");
      return;
    }

    try {
      debugPrint("🏁 Ending stream for user: ${user.userId}");
      final snapshot = await _firestore
          .collection(_collection)
          .where('hostId', isEqualTo: user.userId)
          .get();

      if (snapshot.docs.isEmpty) {
        debugPrint("⚠️ No active stream found in Firestore to delete");
      }

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
        debugPrint("🗑️ Deleted stream document: ${doc.id}");
      }
      currentStreamId = null;
      currentStreamType = null;
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Error in endMyStream: $e");
      rethrow;
    }
  }

  /// Update stream heartbeat
  Future<void> updateHeartbeat(String streamId) async {
    await _firestore.collection(_collection).doc(streamId).update({
      'lastActive': FieldValue.serverTimestamp(),
    });
  }

  /// Update stream type
  Future<void> updateStreamType(StreamType type) async {
    if (currentStreamId == null) return;
    await _firestore.collection(_collection).doc(currentStreamId).update({
      'type': type.name,
    });
    currentStreamType = type;
    notifyListeners();
  }

  /// Link this stream to a PK battle channel
  Future<void> linkStreamToPk({
    required String pkChannelId,
    required String opponentName,
    required String opponentImage,
    String opponentId = '',
  }) async {
    if (currentStreamId == null) return;
    await _firestore.collection(_collection).doc(currentStreamId).update({
      'pkChannelId': pkChannelId,
      'type': StreamType.pk.name,
      'opponentName': opponentName,
      'opponentImage': opponentImage,
      'opponentId': opponentId,
    });
    currentStreamType = StreamType.pk;
    notifyListeners();
  }

  /// Track a sent PK invite and update stream when accepted
  void trackPkInvite(String inviteId) {
    _inviteSubscription?.cancel();
    debugPrint("📡 Provider tracking PK invite: $inviteId");
    _inviteSubscription = _inviteService.listenToInvite(inviteId).listen((invite) {
      if (invite != null) {
        if (invite.status == PkInviteStatus.accepted) {
          debugPrint("✅ PK invite $inviteId accepted! Linking stream...");
          showSnackbar(message: "${invite.inviteeName} accepted your PK challenge!");
          linkStreamToPk(
            pkChannelId: invite.channelId,
            opponentName: invite.inviteeName,
            opponentImage: invite.inviteeAvatar,
            opponentId: invite.inviteeId,
          );
          _inviteSubscription?.cancel();
          _inviteSubscription = null;
        } else if (invite.status == PkInviteStatus.declined) {
          debugPrint("❌ PK invite $inviteId declined.");
          showSnackbar(message: "${invite.inviteeName} declined your PK challenge.", isError: true);
          _inviteSubscription?.cancel();
          _inviteSubscription = null;
        }
      }
    });
  }

  /// Handle an incoming invite that was accepted by the current user
  Future<void> handleAcceptedInvite(PkInvite invite) async {
    debugPrint("🤝 Handling accepted PK invite: ${invite.id}");
    
    // 1. Update status in Firestore
    await _inviteService.updateInviteStatus(invite.id, PkInviteStatus.accepted);

    // 2. Link existing stream or start a new one
    if (currentStreamId != null) {
      await linkStreamToPk(
        pkChannelId: invite.channelId,
        opponentName: invite.inviterName,
        opponentImage: invite.inviterAvatar,
        opponentId: invite.inviterId,
      );
    } else {
      // Start a new stream as PK
      await startStream(
        title: "${invite.inviterName} vs Me",
        type: StreamType.pk,
      );
      // Then link it to the PK channel
      await linkStreamToPk(
        pkChannelId: invite.channelId,
        opponentName: invite.inviterName,
        opponentImage: invite.inviterAvatar,
        opponentId: invite.inviterId,
      );
    }
  }

  @override
  void dispose() {
    _inviteSubscription?.cancel();
    super.dispose();
  }
}
