import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:globilive/firebase_services/services/pk_invite_service.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';

class CallListenerService {
  static StreamSubscription? _firestoreSubscription;
  static StreamSubscription? _fcmSubscription;
  static StreamSubscription? _pkInviteSubscription;
  static BuildContext? _context;
  static final Set<String> _processedCallIds = {};
  static DateTime? _lastCallTime;
  static final PkInviteService _pkInviteService = PkInviteService();

  static void initialize(BuildContext context) {
    _context = context;
    _listenToFirestoreCalls(context);
    _listenToFCMNotifications(context);
    _listenToPkInvites(context);
  }

  static void _listenToPkInvites(BuildContext context) {
    final user = context.read<UserManager>().currentUser;
    if (user == null) return;

    _pkInviteSubscription = _pkInviteService.listenForInvites(user.userId!).listen((invites) {
      if (invites.isNotEmpty && _context != null && _context!.mounted) {
        _handleIncomingPkInvite(invites.first, _context!);
      }
    });
  }

  static void _handleIncomingPkInvite(PkInvite invite, BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    // Prevent multiple dialogs if already in a PK-related screen
    // or if the user is already looking at an invite.
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("PK Battle Invite"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundImage: invite.inviterAvatar.isNotEmpty 
                  ? NetworkImage(invite.inviterAvatar) 
                  : null,
              child: invite.inviterAvatar.isEmpty ? const Icon(Icons.person, size: 40) : null,
            ),
            const SizedBox(height: 16),
            Text(
              "${invite.inviterName} has invited you to a PK Battle!",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await _pkInviteService.updateInviteStatus(invite.id, PkInviteStatus.declined);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Decline", style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                if (context.mounted) {
                  final liveProvider = context.read<LiveStreamProvider>();
                  
                  // Use the provider to handle acceptance and stream linking
                  await liveProvider.handleAcceptedInvite(invite);
                  
                  if (context.mounted) {
                    Navigator.pop(context);
                    
                    // Redirect to PK Match Screen
                    Navigator.pushNamed(
                      context,
                      AppRouteNames.streamerPkMatchScreen,
                    );
                  }
                }
              } catch (e) {
                log("Error accepting PK invite: $e");
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Accept", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  static void _listenToFirestoreCalls(BuildContext context) {
    final user = context.read<UserManager>().currentUser;
    if (user == null) return;

    _firestoreSubscription = FirebaseFirestore.instance
        .collection('globiliveCalls')
        .where('receiverId', isEqualTo: user.userId!)
        .where('state', isEqualTo: 'calling')
        .snapshots()
        .listen(
          (snapshot) {
            for (var change in snapshot.docChanges) {
              if (change.type == DocumentChangeType.added) {
                final data = change.doc.data()!;
                if (_context != null && _context!.mounted) {
                  _handleIncomingCall(data, _context!);
                }
              }
            }
          },
          onError: (error) {
            log('Firestore listener error: $error');
          },
        );
  }

  static void _listenToFCMNotifications(BuildContext context) {
    _fcmSubscription = FirebaseMessagingServices.incomingCallStream.listen(
      (data) {
        // Prevent duplicate processing
        final callId = data['callId'] as String?;
        if (callId != null && !_processedCallIds.contains(callId)) {
          _processedCallIds.add(callId);

          // Clean up old call IDs after 60 seconds
          Future.delayed(const Duration(seconds: 60), () {
            _processedCallIds.remove(callId);
          });

          if (_context != null && _context!.mounted) {
            _handleIncomingCall(data, _context!);
          }
        }
      },
      onError: (error) {
        log('FCM listener error: $error');
      },
    );
  }

  static void _handleIncomingCall(
    Map<String, dynamic> callData,
    BuildContext context,
  ) {
    try {
      final now = DateTime.now();
      if (_lastCallTime != null &&
          now.difference(_lastCallTime!).inSeconds < 2) {
        log('Ignoring rapid incoming call');
        return;
      }
      _lastCallTime = now;

      // Check current route safely
      final currentRoute = ModalRoute.of(context)?.settings.name;

      // Don't show if we're already in a call screen
      if (currentRoute == AppRouteNames.callScreen ||
          currentRoute == AppRouteNames.incomingCallScreen) {
        log('Already in call screen, ignoring');
        return;
      }

      // Check if context is still valid and mounted
      if (!context.mounted) {
        log('Context no longer mounted');
        return;
      }

      log('Navigating to incoming call screen with data: $callData');
      Navigator.pushNamed(
        context,
        AppRouteNames.incomingCallScreen,
        arguments: callData,
      );
    } catch (e) {
      log('Error handling incoming call: $e');
    }
  }

  static void dispose() {
    _firestoreSubscription?.cancel();
    _fcmSubscription?.cancel();
    _pkInviteSubscription?.cancel();
    _context = null;
    _processedCallIds.clear();
  }
}
