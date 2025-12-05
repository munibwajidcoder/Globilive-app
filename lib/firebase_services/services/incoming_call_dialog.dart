// Add this to your main app or a service
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';

class CallListener {
  static void listenForIncomingCalls(BuildContext context) {
    final user = context.read<UserManager>().currentUser;
    if (user == null) return;

    FirebaseFirestore.instance
        .collection('calls')
        .where('receiverId', isEqualTo: user.userId!)
        .where('state', isEqualTo: 'calling')
        .snapshots()
        .listen((snapshot) {
          for (var doc in snapshot.docChanges) {
            if (doc.type == DocumentChangeType.added) {
              final data = doc.doc.data()!;
              _showIncomingCallDialog(context, data);
            }
          }
        });
  }

  static void _showIncomingCallDialog(
    BuildContext context,
    Map<String, dynamic> callData,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Incoming ${callData['type'] == 'video' ? 'Video' : 'Audio'} Call',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: callData['callerImage'] != null
                    ? NetworkImage(callData['callerImage'])
                    : null,
                child: callData['callerImage'] == null
                    ? Icon(Icons.person, size: 40)
                    : null,
              ),
              const SizedBox(height: 10),
              Text(
                callData['callerName'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Reject call
                FirebaseFirestore.instance
                    .collection('calls')
                    .doc(callData['callId'])
                    .update({'state': 'rejected'});
              },
              child: const Text('Decline', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Navigate to call screen
                Navigator.pushNamed(
                  context,
                  AppRouteNames.callScreen,
                  arguments: {
                    'channelId': callData['channelId'],
                    'token': '', // You need to generate token here
                    'isVideo': callData['type'] == 'video',
                    'receiverID': callData['callerId'],
                    'receiverName': callData['callerName'],
                    'receiverProfileImage': callData['callerImage'],
                    'isInitiator': false,
                  },
                );
              },
              child: const Text(
                'Accept',
                style: TextStyle(color: Colors.green),
              ),
            ),
          ],
        );
      },
    );
  }
}
