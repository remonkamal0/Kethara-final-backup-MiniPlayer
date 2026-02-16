import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';

import '../../core/constants/color_managers.dart';
import '../../core/services/audio_player_service.dart';

class NowPlayingPage extends StatefulWidget {
  final List<Map<String, String>> playlist;
  final int startIndex;

  const NowPlayingPage({
    super.key,
    required this.playlist,
    required this.startIndex,
  });

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  final AudioPlayerService _audioService = AudioPlayerService();
  
  Map<String, String>? _currentTrack;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  bool _isMuted = false;
  bool _isRepeating = false;

  bool _isSamePlaylist(List<Map<String, String>> a, List<Map<String, String>> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final aUrl = a[i]['audioUrl'] ?? '';
      final bUrl = b[i]['audioUrl'] ?? '';
      if (aUrl != bUrl) return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _audioService.initialize();

    final current = _audioService.currentTrack;
    final samePlaylist = _isSamePlaylist(_audioService.playlist, widget.playlist);
    final sameIndex = _audioService.currentIndex == widget.startIndex;
    final hasCurrent = current != null;

    if (!(hasCurrent && samePlaylist && sameIndex)) {
      _audioService.playTrack(tracks: widget.playlist, index: widget.startIndex);
    }
    _listenToStreams();
  }

  void _listenToStreams() {
    _audioService.currentTrackStream.listen((track) {
      if (mounted) {
        setState(() {
          _currentTrack = track;
        });
      }
    });

    _audioService.durationStream.listen((d) {
      if (d != null && mounted) {
        setState(() => _duration = d);
      }
    });

    _audioService.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _audioService.isPlayingStream.listen((isPlaying) {
      if (mounted) {
        setState(() => _isPlaying = isPlaying);
      }
    });
  }

  Future<void> _playTrack(int index) async {
    if (index < 0 || index >= widget.playlist.length) return;
    await _audioService.playTrack(tracks: widget.playlist, index: index);
  }

  Future<void> _playNextTrack() async {
    final currentTrack = _currentTrack;
    if (currentTrack != null) {
      final currentIndex = widget.playlist.indexOf(currentTrack);
      if (currentIndex + 1 < widget.playlist.length) {
        await _playTrack(currentIndex + 1);
      }
    }
  }

  Future<void> _playPreviousTrack() async {
    final currentTrack = _currentTrack;
    if (currentTrack != null) {
      final currentIndex = widget.playlist.indexOf(currentTrack);
      if (currentIndex - 1 >= 0) {
        await _playTrack(currentIndex - 1);
      }
    }
  }

  @override
  void dispose() {
    // Don't dispose the global AudioPlayerService since it's a singleton
    // It should only be disposed when the app is closing
    super.dispose();
  }

  String formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: ColorManagers.kWhite),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        backgroundColor: ColorManagers.kBlue,
        title: const Text(
          'مشغل الموسيقى',
          style: TextStyle(color: ColorManagers.kWhite, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              children: [
                RippleAnimation(
                  color: ColorManagers.kBlue,
                  delay: const Duration(milliseconds: 300),
                  repeat: true,
                  minRadius: 75,
                  maxRadius: 140,
                  ripplesCount: 6,
                  duration: const Duration(milliseconds: 1800),
                  child: ClipOval(
                    child: (_currentTrack?['imageUrl'] ?? '').isNotEmpty 
                        ? CachedNetworkImage(
                            imageUrl: _currentTrack!['imageUrl']!,
                            width: screenWidth * 0.7,
                            height: screenWidth * 0.7,
                            fit: BoxFit.cover,
                            placeholder: (context, url) {
                              return Container(
                                width: screenWidth * 0.7,
                                height: screenWidth * 0.7,
                                color: Colors.grey[300],
                                child: const Icon(Icons.music_note, color: Colors.grey, size: 80),
                              );
                            },
                            errorWidget: (context, url, error) {
                              return Container(
                                width: screenWidth * 0.7,
                                height: screenWidth * 0.7,
                                color: Colors.grey[300],
                                child: const Icon(Icons.music_note, color: Colors.grey, size: 80),
                              );
                            },
                          )
                        : Container(
                            width: screenWidth * 0.7,
                            height: screenWidth * 0.7,
                            color: Colors.grey[300],
                            child: const Icon(Icons.music_note, color: Colors.grey, size: 80),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _currentTrack?['title'] ?? '',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _currentTrack?['description'] ?? 'Unknown Album',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Slider(
                    activeColor: ColorManagers.kBlue,
                    min: 0,
                    max: _duration.inSeconds.toDouble(),
                    value: _position.inSeconds.clamp(0, _duration.inSeconds).toDouble(),
                    onChanged: (value) async {
                      final newPosition = Duration(seconds: value.toInt());
                      await _audioService.seek(newPosition);
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatDuration(_duration), style: const TextStyle(color: Colors.grey)),
                    Text(formatDuration(_position), style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.repeat, color: _isRepeating ? ColorManagers.kBlue : ColorManagers.kBrown),
                      onPressed: () => setState(() => _isRepeating = !_isRepeating),
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next, size: 36),
                      onPressed: () => _audioService.playNext(),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        if (_isPlaying) {
                          _audioService.pause();
                        } else {
                          _audioService.play();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        backgroundColor: ColorManagers.kBlue,
                        padding: const EdgeInsets.all(16),
                      ),
                      child: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        color: ColorManagers.kWhite,
                        size: 30,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_previous, size: 36),
                      onPressed: () => _audioService.playPrevious(),
                    ),
                    IconButton(
                      icon: Icon(_isMuted ? Icons.volume_off : Icons.volume_up),
                      onPressed: () {
                        setState(() {
                          _isMuted = !_isMuted;
                          // Note: Volume control would need to be added to AudioPlayerService
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  "كلمات الترنيمة",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: ColorManagers.kRed),
                ),
                const SizedBox(height: 8),
                Text(
                  _currentTrack?['lyrics'] ?? 'No lyrics available.',
                  style: const TextStyle(fontSize: 18, color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}