import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

import 'kethara_audio_handler.dart';

class AudioPlayerService {
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  factory AudioPlayerService() => _instance;
  AudioPlayerService._internal();

  static AudioHandler? _audioHandler;
  static void setAudioHandler(AudioHandler handler) {
    _audioHandler = handler;
  }

  KetharaAudioHandler? get _ketharaHandler {
    final h = _audioHandler;
    if (h is KetharaAudioHandler) return h;
    return null;
  }

  AudioPlayer? get _player {
    return _ketharaHandler?.player;
  }
  
  // Stream controllers for UI updates
  final BehaviorSubject<Map<String, String>?> _currentTrackSubject = BehaviorSubject.seeded(null);
  final BehaviorSubject<bool> _isPlayingSubject = BehaviorSubject.seeded(false);
  final BehaviorSubject<Duration> _positionSubject = BehaviorSubject.seeded(Duration.zero);
  final BehaviorSubject<Duration> _durationSubject = BehaviorSubject.seeded(Duration.zero);
  final BehaviorSubject<List<Map<String, String>>> _playlistSubject = BehaviorSubject.seeded([]);
  final BehaviorSubject<int> _currentIndexSubject = BehaviorSubject.seeded(0);

  // Public getters
  Stream<Map<String, String>?> get currentTrackStream => _currentTrackSubject.stream;
  Stream<bool> get isPlayingStream => _isPlayingSubject.stream;
  Stream<Duration> get positionStream => _positionSubject.stream;
  Stream<Duration> get durationStream => _durationSubject.stream;
  Stream<List<Map<String, String>>> get playlistStream => _playlistSubject.stream;
  Stream<int> get currentIndexStream => _currentIndexSubject.stream;

  Map<String, String>? get currentTrack => _currentTrackSubject.value;
  bool get isPlaying => _isPlayingSubject.value;
  Duration get position => _positionSubject.value;
  Duration get duration => _durationSubject.value;
  List<Map<String, String>> get playlist => _playlistSubject.value;
  int get currentIndex => _currentIndexSubject.value;

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    if (_audioHandler == null) {
      debugPrint('AudioPlayerService: audio handler not set');
      _isInitialized = true;
      return;
    }
    
    _listenToPlayerState();
    _listenToPosition();
    _listenToDuration();
    _listenToCurrentIndex();
    
    _isInitialized = true;
  }

  void _listenToPlayerState() {
    final p = _player;
    if (p == null) return;

    p.playerStateStream.listen((state) {
      if (!_isPlayingSubject.isClosed) {
        _isPlayingSubject.add(state.playing);
      }
      
      if (!_isPlayingSubject.isClosed && state.processingState == ProcessingState.completed) {
        _playNext();
      }
    });
  }

  void _listenToPosition() {
    final p = _player;
    if (p == null) return;

    p.positionStream.listen((position) {
      if (!_positionSubject.isClosed) {
        _positionSubject.add(position);
      }
    });
  }

  void _listenToDuration() {
    final p = _player;
    if (p == null) return;

    p.durationStream.listen((duration) {
      if (!_durationSubject.isClosed && duration != null) {
        _durationSubject.add(duration);
      }
    });
  }

  void _listenToCurrentIndex() {
    final p = _player;
    if (p == null) return;

    p.currentIndexStream.listen((index) {
      if (index == null) return;

      if (!_currentIndexSubject.isClosed) {
        _currentIndexSubject.add(index);
      }

      final tracks = playlist;
      if (index >= 0 && index < tracks.length) {
        if (!_currentTrackSubject.isClosed) {
          _currentTrackSubject.add(tracks[index]);
        }
      }
    });
  }

  Future<void> playTrack({
    required List<Map<String, String>> tracks,
    required int index,
  }) async {
    if (tracks.isEmpty || index < 0 || index >= tracks.length) return;

    _playlistSubject.add(tracks);
    _currentIndexSubject.add(index);
    _currentTrackSubject.add(tracks[index]);

    final handler = _ketharaHandler;
    if (handler == null) {
      debugPrint('AudioPlayerService: KetharaAudioHandler not available');
      return;
    }

    try {
      debugPrint('Playing track: ${tracks[index]['title']} - URL: ${tracks[index]['audioUrl']}');
      await handler.setPlaylist(tracks: tracks, initialIndex: index);
      await handler.play();
    } catch (e) {
      debugPrint('Error playing track: $e');
    }
  }

  Future<void> play() async {
    try {
      await _audioHandler?.play();
    } catch (e) {
      debugPrint('Error playing: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _audioHandler?.pause();
    } catch (e) {
      debugPrint('Error pausing: $e');
    }
  }

  Future<void> seek(Duration position) async {
    try {
      await _audioHandler?.seek(position);
    } catch (e) {
      debugPrint('Error seeking: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _audioHandler?.stop();
    } catch (e) {
      debugPrint('Error stopping: $e');
    }

    if (!_isPlayingSubject.isClosed) {
      _isPlayingSubject.add(false);
    }
    if (!_positionSubject.isClosed) {
      _positionSubject.add(Duration.zero);
    }
    if (!_durationSubject.isClosed) {
      _durationSubject.add(Duration.zero);
    }
    if (!_currentTrackSubject.isClosed) {
      _currentTrackSubject.add(null);
    }
    if (!_playlistSubject.isClosed) {
      _playlistSubject.add([]);
    }
    if (!_currentIndexSubject.isClosed) {
      _currentIndexSubject.add(0);
    }
  }

  Future<void> playNext() async {
    try {
      await _audioHandler?.skipToNext();
    } catch (_) {
      _playNext();
    }
  }

  void _playNext() {
    final tracks = playlist;
    final currentIdx = currentIndex;
    
    if (currentIdx < tracks.length - 1) {
      playTrack(tracks: tracks, index: currentIdx + 1);
    }
  }

  Future<void> playPrevious() async {
    try {
      await _audioHandler?.skipToPrevious();
      return;
    } catch (_) {}

    final tracks = playlist;
    final currentIdx = currentIndex;
    if (currentIdx > 0) {
      playTrack(tracks: tracks, index: currentIdx - 1);
    }
  }

  void dispose() {
    _player?.dispose();
    _currentTrackSubject.close();
    _isPlayingSubject.close();
    _positionSubject.close();
    _durationSubject.close();
    _playlistSubject.close();
    _currentIndexSubject.close();
  }
}
