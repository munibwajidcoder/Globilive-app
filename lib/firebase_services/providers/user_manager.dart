import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:globilive/firebase_services/model/user_model.dart';

class UserManager extends ChangeNotifier with WidgetsBindingObserver {
  static final UserManager _instance = UserManager._internal();
  factory UserManager() => _instance;
  UserManager._internal();

  UserModel? _currentUser;
  bool _isLoading = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  StreamSubscription<DocumentSnapshot>? _userSubscription;
  Timer? _presenceTimer;
  bool _initialized = false;
  DateTime? _lastPresenceUpdate;
  bool _isSyncing = false;

  static const Duration _presenceInterval = Duration(seconds: 30);
  static const int _presenceThrottleSeconds = 60;

  // ---------------------------- INITIALIZE ----------------------------
  void initialize() {
    if (_initialized) return;
    _initialized = true;

    WidgetsBinding.instance.addObserver(this);

    _setupUserStream();

    _setOnlineStatus(true);
    _startPresenceTimer();

    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _setupUserStream();
        _setOnlineStatus(true);
        _startPresenceTimer();
      } else {
        clearUser();
      }
    });
  }

  // ---------------------------- PRESENCE TIMER ----------------------------
  void _startPresenceTimer() {
    if (_presenceTimer != null && _presenceTimer!.isActive) return;

    _presenceTimer = Timer.periodic(_presenceInterval, (_) {
      _setOnlineStatus(true);
    });
  }

  void _stopPresenceTimer() {
    _presenceTimer?.cancel();
    _presenceTimer = null;
  }

  // ---------------------------- DEFAULTS ----------------------------
  final Map<String, dynamic> _defaultFields = {
    'isOnline': true,
    'lastSeen': FieldValue.serverTimestamp(),
    'isNotificationOn': true,
    'isHost': true,
  };

  // ---------------------------- USER STREAM ----------------------------
  void _setupUserStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _userSubscription?.cancel();

    _isLoading = true;
    notifyListeners();

    final docRef = FirebaseFirestore.instance
        .collection('globiliveUsers')
        .doc(uid);

    // Ensure defaults exist once
    docRef.get().then((snapshot) {
      if (!snapshot.exists) {
        docRef.set(_defaultFields, SetOptions(merge: true));
      } else {
        final data = snapshot.data()!;
        bool needsDefaults = false;
        for (final key in _defaultFields.keys) {
          if (!data.containsKey(key)) {
            needsDefaults = true;
            break;
          }
        }
        if (needsDefaults) {
          docRef.set(_defaultFields, SetOptions(merge: true));
        }
      }
    });

    // Listen for live changes
    _userSubscription = docRef.snapshots().listen(
      (snapshot) {
        if (snapshot.exists && snapshot.data() != null) {
          _currentUser = UserModel.fromMap(snapshot.data()!);
        }
        _isLoading = false;
        notifyListeners();
      },
      onError: (err) {
        _isLoading = false;
        notifyListeners();
        if (kDebugMode) print("User Stream Error: $err");
      },
    );
  }

  // ---------------------------- REFRESH USER ----------------------------
  Future<void> refreshUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _isLoading = true;
    notifyListeners();

    final docRef = FirebaseFirestore.instance
        .collection('globiliveUsers')
        .doc(uid);
    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      await docRef.update(_defaultFields);
      final updatedSnapshot = await docRef.get();
      if (updatedSnapshot.data() != null) {
        _currentUser = UserModel.fromMap(updatedSnapshot.data()!);
      }
    } else {
      final data = snapshot.data()!;
      bool needsDefaults = false;

      for (final key in _defaultFields.keys) {
        if (!data.containsKey(key)) {
          needsDefaults = true;
          break;
        }
      }

      if (needsDefaults) {
        await docRef.update(_defaultFields);
        final updatedSnapshot = await docRef.get();
        if (updatedSnapshot.data() != null) {
          _currentUser = UserModel.fromMap(updatedSnapshot.data()!);
        }
      } else {
        _currentUser = UserModel.fromMap(data);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // ---------------------------- UPDATE USER ----------------------------
  void updateUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
    _syncUserToFirestore();
  }

  // ---------------------------- CLEAR USER ----------------------------
  Future<void> clearUser() async {
    try {
      await _setOnlineStatus(false);
    } catch (_) {}

    _currentUser = null;
    await _userSubscription?.cancel();
    _userSubscription = null;
    _stopPresenceTimer();
    _isLoading = false;
    notifyListeners();
  }

  // ---------------------------- ONLINE STATUS ----------------------------
  Future<void> _setOnlineStatus(bool isOnline) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    if (isOnline) {
      if (_lastPresenceUpdate != null) {
        final diff = DateTime.now().difference(_lastPresenceUpdate!).inSeconds;
        if (diff < _presenceThrottleSeconds) return;
      }
      _lastPresenceUpdate = DateTime.now();
    }

    final docRef = FirebaseFirestore.instance
        .collection('globiliveUsers')
        .doc(uid);

    try {
      await docRef.update({
        'isOnline': isOnline,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) print("Set Online Status Error: $e");
    }
  }

  // ---------------------------- AUTOMATIC FIRESTORE SYNC ----------------------------
  Future<void> _syncUserToFirestore() async {
    if (_currentUser == null || _isSyncing) return;
    _isSyncing = true;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      _isSyncing = false;
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('globiliveUsers')
          .doc(uid)
          .set(_currentUser!.toMap(), SetOptions(merge: true));
    } catch (e) {
      if (kDebugMode) print("Sync User Error: $e");
    } finally {
      _isSyncing = false;
    }
  }

  // ---------------------------- LIFECYCLE ----------------------------
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (_currentUser == null) return;

    if (state == AppLifecycleState.resumed) {
      _setOnlineStatus(true);
      _startPresenceTimer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _setOnlineStatus(false);
      _stopPresenceTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _userSubscription?.cancel();
    _stopPresenceTimer();
    super.dispose();
  }
}
