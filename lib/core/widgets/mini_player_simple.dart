import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/audio_player_service.dart';
import '../../features/Now_Playing_Screen/NowPlayingPage.dart';
import '../../core/constants/color_managers.dart';

class MiniPlayerSimple extends StatefulWidget {
  const MiniPlayerSimple({super.key});

  @override
  State<MiniPlayerSimple> createState() => _MiniPlayerSimpleState();
}

class _MiniPlayerSimpleState extends State<MiniPlayerSimple> {
  final AudioPlayerService _audioService = AudioPlayerService();
  
  Map<String, String>? _currentTrack;
  bool _isPlaying = false;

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
        setState(() => _isPlaying = isPlaying);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final track = _currentTrack;
    if (track == null) return const SizedBox.shrink();

    final title = track['title'] ?? '';
    final album = track['description'] ?? '';
    final imageUrl = track['imageUrl'] ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: (imageUrl.isNotEmpty)
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 44,
                            height: 44,
                            color: Colors.grey[300],
                            child: const Icon(Icons.music_note, color: Colors.grey, size: 20),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 44,
                            height: 44,
                            color: Colors.grey[300],
                            child: const Icon(Icons.music_note, color: Colors.grey, size: 20),
                          ),
                        )
                      : Container(
                          width: 44,
                          height: 44,
                          color: Colors.grey[300],
                          child: const Icon(Icons.music_note, color: Colors.grey, size: 20),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (album.isNotEmpty)
                        Text(
                          album,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                  onPressed: () {
                    _audioService.stop();
                  },
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),

                IconButton(
                  icon: const Icon(Icons.skip_next, size: 22),
                  onPressed: () => _audioService.playNext(),
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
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
                      size: 22,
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
                IconButton(
                  icon: const Icon(Icons.skip_previous, size: 22),
                  onPressed: () => _audioService.playPrevious(),
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
