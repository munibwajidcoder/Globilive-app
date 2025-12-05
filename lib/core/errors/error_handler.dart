// Add this utility class
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CallErrorHandler {
  static void handleError(BuildContext context, dynamic error) {
    String message = 'An error occurred';

    if (error is PlatformException) {
      message = error.message ?? 'Platform error occurred';
    } else if (error is String) {
      message = error;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// import 'package:flutter/material.dart';

// class ErrorHandler {
//   static final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

//   /// Log a non-fatal error to Crashlytics
//   static void logError(
//     dynamic error,
//     StackTrace? stackTrace, {
//     String? reason,
//   }) {
//     try {
//       if (reason != null) {
//         _crashlytics.setCustomKey('error_reason', reason);
//       }
//       _crashlytics.recordError(error, stackTrace, fatal: false);
//     } catch (e) {
//       debugPrint('Failed to log error to Crashlytics: $e');
//     }
//   }

//   /// Log a fatal error to Crashlytics
//   static void logFatalError(
//     dynamic error,
//     StackTrace? stackTrace, {
//     String? reason,
//   }) {
//     try {
//       if (reason != null) {
//         _crashlytics.setCustomKey('error_reason', reason);
//       }
//       _crashlytics.recordError(error, stackTrace, fatal: true);
//     } catch (e) {
//       debugPrint('Failed to log fatal error to Crashlytics: $e');
//     }
//   }

//   /// Set user identifier for better crash reporting
//   static void setUserIdentifier(String userId) {
//     try {
//       _crashlytics.setUserIdentifier(userId);
//     } catch (e) {
//       debugPrint('Failed to set user identifier: $e');
//     }
//   }

//   /// Set custom keys for better crash context
//   static void setCustomKey(String key, dynamic value) {
//     try {
//       _crashlytics.setCustomKey(key, value);
//     } catch (e) {
//       debugPrint('Failed to set custom key: $e');
//     }
//   }

//   /// Log a message to Crashlytics
//   static void log(String message) {
//     try {
//       _crashlytics.log(message);
//     } catch (e) {
//       debugPrint('Failed to log message to Crashlytics: $e');
//     }
//   }

//   /// Handle async errors in a try-catch block
//   static Future<T> handleAsync<T>(
//     Future<T> Function() operation, {
//     String? errorMessage,
//     T? defaultValue,
//   }) async {
//     try {
//       return await operation();
//     } catch (error, stackTrace) {
//       logError(error, stackTrace, reason: errorMessage);
//       if (defaultValue != null) {
//         return defaultValue;
//       }
//       rethrow;
//     }
//   }

//   /// Handle errors in a try-catch block with custom error handling
//   static T handleSync<T>(
//     T Function() operation, {
//     String? errorMessage,
//     T? defaultValue,
//   }) {
//     try {
//       return operation();
//     } catch (error, stackTrace) {
//       logError(error, stackTrace, reason: errorMessage);
//       if (defaultValue != null) {
//         return defaultValue;
//       }
//       rethrow;
//     }
//   }
// }
