import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/audio_player_service.dart';
import '../../features/Now_Playing_Screen/NowPlayingPage.dart';
import '../../core/constants/color_managers.dart';

class MiniPlayer extends StatefulWidget {
  const MiniPlayer({super.key});

  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  final AudioPlayerService _audioService = AudioPlayerService();
  
  Map<String, String>? _currentTrack;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _audioService.initialize();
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

    _audioService.isPlayingStream.listen((isPlaying) {
      if (mounted) {
        setState(() {
          _isPlaying = isPlaying;
        });
      }
    });

    _audioService.positionStream.listen((position) {
      if (mounted) {
        setState(() {
          _position = position;
        });
      }
    });

    _audioService.durationStream.listen((duration) {
      if (mounted) {
        setState(() {
          _duration = duration;
        });
      }
    });
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  double _getProgress() {
    if (_duration.inSeconds == 0) return 0.0;
    return _position.inSeconds / _duration.inSeconds;
  }

  @override
  Widget build(BuildContext context) {
    // Always show MiniPlayer, but show placeholder when no track
    if (_currentTrack == null) {
      debugPrint('MiniPlayer: No current track, showing placeholder');
      return Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'لا يوجد ترنيمة قيد التشغيل',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    debugPrint('MiniPlayer: Showing track - ${_currentTrack!['title']}');
    
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: _getProgress(),
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(ColorManagers.kBlue),
            minHeight: 2,
          ),
          // Mini player content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Album art
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: (_currentTrack!['imageUrl'] ?? '').isNotEmpty 
                      ? CachedNetworkImage(
                          imageUrl: _currentTrack!['imageUrl']!,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 40,
                            height: 40,
                            color: Colors.grey[300],
                            child: const Icon(Icons.music_note, color: Colors.grey, size: 20),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 40,
                            height: 40,
                            color: Colors.grey[300],
                            child: const Icon(Icons.music_note, color: Colors.grey, size: 20),
                          ),
                        )
                      : Container(
                          width: 40,
                          height: 40,
                          color: Colors.grey[300],
                          child: const Icon(Icons.music_note, color: Colors.grey, size: 20),
                        ),
                ),
                const SizedBox(width: 12),
                
                // Track info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _currentTrack!['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (_currentTrack!['description'] != null && _currentTrack!['description']!.isNotEmpty)
                        Text(
                          _currentTrack!['description']!,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                
                // Controls
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatDuration(_position),
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    Text(
                      _formatDuration(_duration),
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
                
                const SizedBox(width: 12),
                
                // Control buttons
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Previous button

                    IconButton(
                      icon: const Icon(Icons.skip_next, size: 24),
                      onPressed: () => _audioService.playNext(),
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    ),
                    
                    // Play/Pause button
                    Container(
                      decoration: BoxDecoration(
                        color: _isPlaying ? ColorManagers.kBlue : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: ColorManagers.kBlue, width: 2),
                      ),
                      child: IconButton(
                        icon: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: _isPlaying ? Colors.white : ColorManagers.kBlue,
                          size: 24,
                        ),
                        onPressed: () {
                          if (_isPlaying) {
                            _audioService.pause();
                          } else {
                            _audioService.play();
                          }
                        },
                        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                    ),
                    
                    // Next button
                    IconButton(
                      icon: const Icon(Icons.skip_previous, size: 24),
                      onPressed: () => _audioService.playPrevious(),
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Expand hint
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => NowPlayingPage(
                    playlist: _audioService.playlist,
                    startIndex: _audioService.currentIndex,
                  ),
                ),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: const Center(
                child: Icon(
                  Icons.keyboard_arrow_up,
                  color: Colors.grey,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
