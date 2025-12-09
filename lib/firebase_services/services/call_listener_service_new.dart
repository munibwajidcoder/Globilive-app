import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';

class CallListenerService {
  static StreamSubscription? _firestoreSubscription;
  static StreamSubscription? _fcmSubscription;
  static BuildContext? _context;
  static final Set<String> _processedCallIds = {};
  static DateTime? _lastCallTime;

  static void initialize(BuildContext context) {
    _context = context;
    _listenToFirestoreCalls(context);
    _listenToFCMNotifications(context);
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
      // Throttle incoming calls - prevent multiple rapid calls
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
    _context = null;
    _processedCallIds.clear();
  }
}
