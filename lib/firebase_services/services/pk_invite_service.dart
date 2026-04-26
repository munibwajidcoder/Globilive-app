import 'package:cloud_firestore/cloud_firestore.dart';

enum PkInviteStatus { pending, accepted, declined }

class PkInvite {
  final String id;
  final String inviterId;
  final String inviterName;
  final String inviterAvatar;
  final String inviteeId;
  final String inviteeName;
  final String inviteeAvatar;
  final String channelId;
  final PkInviteStatus status;
  final DateTime createdAt;

  PkInvite({
    required this.id,
    required this.inviterId,
    required this.inviterName,
    required this.inviterAvatar,
    required this.inviteeId,
    required this.inviteeName,
    required this.inviteeAvatar,
    required this.channelId,
    required this.status,
    required this.createdAt,
  });

  factory PkInvite.fromMap(String id, Map<String, dynamic> map) {
    return PkInvite(
      id: id,
      inviterId: map['inviterId'] ?? '',
      inviterName: map['inviterName'] ?? '',
      inviterAvatar: map['inviterAvatar'] ?? '',
      inviteeId: map['inviteeId'] ?? '',
      inviteeName: map['inviteeName'] ?? '',
      inviteeAvatar: map['inviteeAvatar'] ?? '',
      channelId: map['channelId'] ?? '',
      status: PkInviteStatus.values.firstWhere(
        (e) => e.name == (map['status'] ?? 'pending'),
        orElse: () => PkInviteStatus.pending,
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'inviterId': inviterId,
      'inviterName': inviterName,
      'inviterAvatar': inviterAvatar,
      'inviteeId': inviteeId,
      'inviteeName': inviteeName,
      'inviteeAvatar': inviteeAvatar,
      'channelId': channelId,
      'status': status.name,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

class PkInviteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'globilivePkInvites';

  Future<String> sendInvite({
    required String inviterId,
    required String inviterName,
    required String inviterAvatar,
    required String inviteeId,
    required String inviteeName,
    required String inviteeAvatar,
    required String channelId,
  }) async {
    final docRef = await _firestore.collection(_collection).add({
      'inviterId': inviterId,
      'inviterName': inviterName,
      'inviterAvatar': inviterAvatar,
      'inviteeId': inviteeId,
      'inviteeName': inviteeName,
      'inviteeAvatar': inviteeAvatar,
      'channelId': channelId,
      'status': PkInviteStatus.pending.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Stream<List<PkInvite>> listenForInvites(String userId) {
    return _firestore
        .collection(_collection)
        .where('inviteeId', isEqualTo: userId)
        .where('status', isEqualTo: PkInviteStatus.pending.name)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => PkInvite.fromMap(doc.id, doc.data()))
            .toList());
  }

  Stream<PkInvite?> listenToInvite(String inviteId) {
    return _firestore
        .collection(_collection)
        .doc(inviteId)
        .snapshots()
        .map((doc) => doc.exists ? PkInvite.fromMap(doc.id, doc.data()!) : null);
  }

  Future<void> updateInviteStatus(String inviteId, PkInviteStatus status) async {
    await _firestore.collection(_collection).doc(inviteId).update({
      'status': status.name,
    });
  }

  Stream<PkInvite?> listenForAcceptedInvite(String userId) {
    return _firestore
        .collection(_collection)
        .where('inviterId', isEqualTo: userId)
        .where('status', isEqualTo: PkInviteStatus.accepted.name)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isNotEmpty
            ? PkInvite.fromMap(snap.docs.first.id, snap.docs.first.data())
            : null);
  }
}
