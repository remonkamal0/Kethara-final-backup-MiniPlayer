import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class KetharaAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  final List<Map<String, String>> _tracks = [];

  KetharaAudioHandler() {
    _player.playbackEventStream.listen(_broadcastState);
    _player.currentIndexStream.listen((index) {
      if (index == null) return;
      _updateMediaItem(index);
    });
  }

  AudioPlayer get player => _player;

  List<Map<String, String>> get tracks => List.unmodifiable(_tracks);

  int get currentIndex => _player.currentIndex ?? 0;

  Uri? _tryParseUri(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return null;
    final uri = Uri.tryParse(s);
    if (uri == null) return null;
    if (!uri.hasScheme) return null;
    return uri;
  }

  Future<void> setPlaylist({
    required List<Map<String, String>> tracks,
    required int initialIndex,
  }) async {
    try {
      _tracks
        ..clear()
        ..addAll(tracks);

      if (tracks.isEmpty || initialIndex < 0 || initialIndex >= tracks.length) {
        return;
      }

      final sources = <AudioSource>[];
      for (final t in tracks) {
        final audioUri = _tryParseUri(t['audioUrl']);
        if (audioUri == null) {
          sources.add(
            AudioSource.uri(
              Uri.parse('about:blank'),
              tag: t,
            ),
          );
          continue;
        }

        sources.add(
          AudioSource.uri(
            audioUri,
            tag: t,
          ),
        );
      }

      final playlist = ConcatenatingAudioSource(children: sources);
      await _player.setAudioSource(playlist, initialIndex: initialIndex);

      queue.add(
        tracks
            .map(
              (t) => MediaItem(
                id: t['audioUrl'] ?? '',
                title: t['title'] ?? '',
                album: t['description'],
                artUri: _tryParseUri(t['imageUrl']),
              ),
            )
            .toList(),
      );

      await _updateMediaItem(initialIndex);
    } catch (_) {
      // prevent unhandled exceptions from crashing the app
    }
  }

  Future<void> _updateMediaItem(int index) async {
    if (index < 0 || index >= _tracks.length) return;

    final t = _tracks[index];
    mediaItem.add(
      MediaItem(
        id: t['audioUrl'] ?? '',
        title: t['title'] ?? '',
        album: t['description'],
        artUri:
            (t['imageUrl'] ?? '').isNotEmpty ? Uri.parse(t['imageUrl']!) : null,
      ),
    );
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;

    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: const {
          ProcessingState.idle: AudioProcessingState.idle,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[_player.processingState]!,
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: event.currentIndex,
      ),
    );
  }

  @override
  Future<void> play() async {
    try {
      await _player.play();
    } catch (_) {}
  }

  @override
  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    try {
      await super.stop();
    } catch (_) {}
  }

  @override
  Future<void> seek(Duration position) async {
    try {
      await _player.seek(position);
    } catch (_) {}
  }

  @override
  Future<void> skipToNext() async {
    try {
      if (!_player.hasNext) return;
      await _player.seekToNext();
      final idx = _player.currentIndex;
      if (idx != null) {
        await _updateMediaItem(idx);
      }
    } catch (_) {}
  }

  @override
  Future<void> skipToPrevious() async {
    try {
      if (!_player.hasPrevious) return;
      await _player.seekToPrevious();
      final idx = _player.currentIndex;
      if (idx != null) {
        await _updateMediaItem(idx);
      }
    } catch (_) {}
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    try {
      if (index < 0 || index >= _tracks.length) return;
      await _player.seek(Duration.zero, index: index);
      await _updateMediaItem(index);
    } catch (_) {}
  }
}
