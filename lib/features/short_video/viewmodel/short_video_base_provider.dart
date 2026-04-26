import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/model/short_model.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

abstract class ShortVideoBaseProvider with ChangeNotifier {
  List<ShortModel> _reels = [];
  int _currentIndex = 0;
  bool _isLoading = false;
  bool _isPaused = false;
  DocumentSnapshot? _lastDocument;
  bool _hasMore = true;

  final Map<int, Player> _players = {};
  final Map<int, VideoController> _controllers = {};

  List<ShortModel> get reels => _reels;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;
  bool get isPaused => _isPaused;
  bool get hasMore => _hasMore;

  String get collectionPath => 'globiliveShorts';
  
  // To be overridden by subclasses to provide specific sorting/filtering
  Query get baseQuery;

  void setReels(List<ShortModel> reels) {
    _reels = reels;
    _currentIndex = 0;
    _lastDocument = null; // Reset pagination
    _hasMore = true;     // Reset hasMore flag
    _initializePlayers(0);
    notifyListeners();
  }

  Future<void> fetchMoreReels() async {
    if (_isLoading || !_hasMore) return;
    _isLoading = true;
    notifyListeners();

    try {
      Query query = baseQuery.limit(10);

      if (_lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();
      if (snapshot.docs.length < 10) {
        _hasMore = false;
      }

      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;
        final newReels = snapshot.docs.map((doc) => ShortModel.fromMap(doc.data() as Map<String, dynamic>)).toList();
        _reels.addAll(newReels);
        _initializePlayers(_currentIndex);
      }
    } catch (e) {
      debugPrint("Error fetching reels: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void onVideoChanged(int newIndex) {
    if (newIndex == _currentIndex || newIndex < 0 || newIndex >= _reels.length) return;
    
    // Pause previous
    _players[_currentIndex]?.pause();
    
    _currentIndex = newIndex;
    _isPaused = false; // Reset pause state for new video
    
    // Play current
    _players[_currentIndex]?.play();
    
    _initializePlayers(newIndex);
    
    // If near end, fetch more
    if (newIndex >= _reels.length - 3) {
      fetchMoreReels();
    }
    
    notifyListeners();
  }

  void _initializePlayers(int index) {
    // Keep 1 ahead and 1 behind to save memory while ensuring smooth transition
    final indicesToKeep = {index, index + 1, index - 1};
    
    // Dispose unused players
    final keysToRemove = _players.keys.where((k) => !indicesToKeep.contains(k)).toList();
    for (var key in keysToRemove) {
      _players[key]?.dispose();
      _players.remove(key);
      _controllers.remove(key);
    }

    // Initialize needed players
    for (var i in indicesToKeep) {
      if (i >= 0 && i < _reels.length && !_players.containsKey(i)) {
        final player = Player();
        final controller = VideoController(player);
        
        // Robust looping logic
        player.setPlaylistMode(PlaylistMode.loop);
        player.stream.completed.listen((completed) {
          if (completed) {
            player.seek(Duration.zero);
            player.play();
          }
        });

        player.open(Media(_reels[i].mediaUrl), play: i == index);
        player.setVolume(100.0);
        _players[i] = player;
        _controllers[i] = controller;
      }
    }
  }

  void ensurePlayersInitialized() {
    _initializePlayers(_currentIndex);
    notifyListeners();
  }

  Player? getPlayer(int index) => _players[index];
  VideoController? getController(int index) => _controllers[index];

  Future<void> toggleLike(int index, String userId) async {
    if (index >= 0 && index < _reels.length) {
      final reel = _reels[index];
      final docRef = FirebaseFirestore.instance.collection(collectionPath).doc(reel.shortId);

      if (reel.likedByUserIds.contains(userId)) {
        reel.likedByUserIds.remove(userId);
        await docRef.update({
          'likedByUserIds': FieldValue.arrayRemove([userId])
        });
      } else {
        reel.likedByUserIds.add(userId);
        await docRef.update({
          'likedByUserIds': FieldValue.arrayUnion([userId])
        });
      }
      notifyListeners();
    }
  }

  Future<void> toggleSave(int index, String userId) async {
    if (index >= 0 && index < _reels.length) {
      final reel = _reels[index];
      final docRef = FirebaseFirestore.instance.collection(collectionPath).doc(reel.shortId);

      if (reel.savedByUserIds.contains(userId)) {
        reel.savedByUserIds.remove(userId);
        await docRef.update({
          'savedByUserIds': FieldValue.arrayRemove([userId])
        });
      } else {
        reel.savedByUserIds.add(userId);
        await docRef.update({
          'savedByUserIds': FieldValue.arrayUnion([userId])
        });
      }
      notifyListeners();
    }
  }

  Future<void> trackShare(int index, String userId) async {
    if (index >= 0 && index < _reels.length) {
      final reel = _reels[index];
      final docRef = FirebaseFirestore.instance.collection(collectionPath).doc(reel.shortId);

      await docRef.update({
        'sharedByUserIds': FieldValue.arrayUnion([userId])
      });
      if (!reel.sharedByUserIds.contains(userId)) {
        reel.sharedByUserIds.add(userId);
      }
      notifyListeners();
    }
  }

  void togglePlayPause() {
    if (_reels.isEmpty) return;
    
    final player = _players[_currentIndex];
    if (player == null) return;

    if (player.state.playing) {
      player.pause();
      _isPaused = true;
    } else {
      player.play();
      _isPaused = false;
    }
    notifyListeners();
  }

  void pauseAll() {
    for (var player in _players.values) {
      player.pause();
    }
    _isPaused = true;
    notifyListeners();
  }

  void pauseCurrentVideo() {
    pauseAll(); // Pause everything to be safe
  }

  void playCurrentVideo() {
    // Only play if we have reels and it's not already playing
    if (_reels.isNotEmpty) {
      _players[_currentIndex]?.play();
      _isPaused = false;
      notifyListeners();
    }
  }

  void clearAllPlayers() {
    pauseAll();
    for (var player in _players.values) {
      player.dispose();
    }
    _players.clear();
    _controllers.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    pauseAll();
    for (var player in _players.values) {
      player.dispose();
    }
    super.dispose();
  }
}
