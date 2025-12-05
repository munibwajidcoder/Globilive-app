import 'dart:async';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';

enum PlayerState { playing, paused, stopped }

class AudioPlayerService extends ChangeNotifier {
  final FlutterSoundPlayer _player = FlutterSoundPlayer();

  bool _isInitialized = false;
  bool _isDisposed = false;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _currentUrl;
  PlayerState _playerState = PlayerState.stopped;

  final StreamController<Duration> _positionController =
      StreamController<Duration>.broadcast();
  final StreamController<PlayerState> _stateController =
      StreamController<PlayerState>.broadcast();
  final StreamController<String> _errorController =
      StreamController<String>.broadcast();

  Stream<Duration> get positionStream => _positionController.stream;
  Stream<PlayerState> get playerStateStream => _stateController.stream;
  Stream<String> get errorStream => _errorController.stream;

  Duration get position => _position;
  Duration get duration => _duration;
  PlayerState get playerState => _playerState;
  bool get isPlaying => _playerState == PlayerState.playing;
  bool get isPaused => _playerState == PlayerState.paused;
  bool get isStopped => _playerState == PlayerState.stopped;
  String? get currentUrl => _currentUrl;

  // Safe add to stream
  void _safeAdd<T>(StreamController<T> controller, T event) {
    if (!_isDisposed && !controller.isClosed) controller.add(event);
  }

  Future<void> initialize() async {
    if (_isInitialized || _isDisposed) return;

    await _player.openPlayer();
    await _player.setSubscriptionDuration(const Duration(milliseconds: 200));
    _setupListeners();

    _isInitialized = true;
    notifyListeners();
  }

  void _setupListeners() {
    _player.onProgress!.listen((event) {
      if (_isDisposed) return;

      _position = event.position;
      // Use event.duration if available, otherwise keep last known
      _duration = event.duration.inMilliseconds > 0
          ? event.duration
          : _duration;

      _safeAdd(_positionController, _position);
      notifyListeners();

      if (_player.isStopped) {
        _playerState = PlayerState.stopped;
        _currentUrl = null;
        _position = Duration.zero;
        _safeAdd(_stateController, PlayerState.stopped);
        _safeAdd(_positionController, Duration.zero);
        notifyListeners();
      }
    });
  }

  Future<void> playAudioFromUrl(String url) async {
    if (_isDisposed) return;

    try {
      if (!_isInitialized) await initialize();

      // Stop previous audio if playing
      if (_playerState != PlayerState.stopped) {
        await _player.stopPlayer();
        _position = Duration.zero;
        _playerState = PlayerState.stopped;
        _safeAdd(_positionController, Duration.zero);
        _safeAdd(_stateController, PlayerState.stopped);
      }

      await _player.startPlayer(
        fromURI: url,
        codec: Codec.aacMP4,
        whenFinished: () {
          if (_isDisposed) return;

          _playerState = PlayerState.stopped;
          _currentUrl = null;
          _position = Duration.zero;
          _safeAdd(_positionController, Duration.zero);
          _safeAdd(_stateController, PlayerState.stopped);
          notifyListeners();
          log("Playback finished");
        },
      );

      _currentUrl = url;
      _playerState = PlayerState.playing;
      _position = Duration.zero;

      _safeAdd(_stateController, PlayerState.playing);
      _safeAdd(_positionController, _position);
      notifyListeners();
      log("Playback started: $url");
    } catch (e) {
      if (!_isDisposed) {
        _safeAdd(_errorController, "Failed to play audio: $e");
        log("Audio play error: $e");
      }
    }
  }

  Future<void> pause() async {
    if (_isDisposed || !isPlaying) return;
    await _player.pausePlayer();
    _playerState = PlayerState.paused;
    _safeAdd(_stateController, PlayerState.paused);
    notifyListeners();
  }

  Future<void> resume() async {
    if (_isDisposed || !isPaused) return;
    await _player.resumePlayer();
    _playerState = PlayerState.playing;
    _safeAdd(_stateController, PlayerState.playing);
    notifyListeners();
  }

  Future<void> stop() async {
    if (_isDisposed || isStopped) return;
    await _player.stopPlayer();
    _playerState = PlayerState.stopped;
    _currentUrl = null;
    _position = Duration.zero;
    _safeAdd(_stateController, PlayerState.stopped);
    _safeAdd(_positionController, Duration.zero);
    notifyListeners();
  }

  Future<void> togglePlayPause(String audioUrl) async {
    if (_currentUrl == audioUrl) {
      if (isPlaying) {
        await pause();
      } else if (isPaused) {
        await resume();
      } else {
        await playAudioFromUrl(audioUrl);
      }
    } else {
      if (isPlaying || isPaused) await stop();
      await playAudioFromUrl(audioUrl);
    }
  }

  Future<void> seek(Duration position) async {
    if (_isDisposed || isStopped) return;
    await _player.seekToPlayer(position);
    _position = position;
    _safeAdd(_positionController, _position);
    notifyListeners();
  }

  @override
  void dispose() async {
    _isDisposed = true;
    try {
      if (!isStopped) await _player.stopPlayer();
      await _player.closePlayer();
    } catch (e) {
      log("Dispose error: $e");
    } finally {
      if (!_positionController.isClosed) _positionController.close();
      if (!_stateController.isClosed) _stateController.close();
      if (!_errorController.isClosed) _errorController.close();
      super.dispose();
    }
  }
}
