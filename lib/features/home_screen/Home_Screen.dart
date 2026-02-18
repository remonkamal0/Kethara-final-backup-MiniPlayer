import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../Now_Playing_Screen/NowPlayingPage.dart';
import '../data/cached_track_image.dart';
import '../data/supabase_service.dart';
import '../models/album.dart';
import '../models/track.dart';
import 'Custom _Album_Card.dart';
import '../../core/services/audio_player_service.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Album> albums = [];
  List<Track> tracks = [];
  List<Track> popularTracks = [];
  List<String> sliderImages = [];
  int currentSliderIndex = 0;
  Set<String> favoriteTrackIds = {};
  bool isLoading = true;
  final AudioPlayerService _audioService = AudioPlayerService();

  @override
  void initState() {
    super.initState();
    _audioService.initialize();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final fetchedAlbums = await SupabaseService.fetchAlbums();
      final fetchedTracks = await SupabaseService.fetchTracks();
      final fetchedSliderImages = await SupabaseService.fetchSliderImages();
      final userId = SupabaseService.client.auth.currentUser?.id ?? '';
      final favIds = await SupabaseService.fetchFavoriteTrackIds(userId);

      fetchedTracks.shuffle();
      final randomTracks = fetchedTracks.take(5).toList();

      setState(() {
        albums = fetchedAlbums;
        tracks = fetchedTracks;
        popularTracks = randomTracks;
        sliderImages = fetchedSliderImages;
        favoriteTrackIds = favIds;
        isLoading = false;
      });
    } catch (e) {
      print("Error loading data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                CarouselSlider(
                  options: CarouselOptions(
                    height: screenWidth * 0.5,
                    autoPlay: true,
                    enlargeCenterPage: true,
                    enlargeStrategy: CenterPageEnlargeStrategy.height,
                    viewportFraction: 0.9,
                    onPageChanged: (index, reason) {
                      setState(() {
                        currentSliderIndex = index;
                      });
                    },
                  ),
                  items: sliderImages.map((imageUrl) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: sliderImages.asMap().entries.map((entry) {
                    bool isActive = currentSliderIndex == entry.key;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: isActive ? 25.0 : 8.0,
                      height: 8.0,
                      margin: const EdgeInsets.symmetric(horizontal: 4.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: isActive ? Colors.red : Colors.grey,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const SectionTitle(title: "الألبوم"),
                const SizedBox(height: 10),
                SizedBox(
                  height: screenWidth * 0.5,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: albums.length,
                    itemBuilder: (context, index) {
                      final album = albums[index];
                      return buildAlbumCard(
                        context: context,
                        albumId: album.id,
                        imageUrl: album.coverUrl ?? '',
                        title: album.title,
                        subtitle: 'Year: ${album.albumYear ?? '-'}',
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                const SectionTitle(title: "الترانيم الاكثر استماعا"),
                const SizedBox(height: 10),
                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: popularTracks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final track = popularTracks[index];
                    final isFavorite = favoriteTrackIds.contains(track.id);

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        final playlist = tracks.map((t) => {
                          'id': t.id,
                          'title': t.title,
                          'description': t.description ?? '',
                          'audioUrl': t.audioUrl ?? '',
                          'imageUrl': t.coverUrl ?? '',
                          'lyrics': t.lyrics ?? '',
                        }).toList();

                        // Debug print to check audio URLs
                        debugPrint('Track ${index}: ${tracks[index].title}');
                        debugPrint('Audio URL: ${tracks[index].audioUrl}');
                        debugPrint('Cover URL: ${tracks[index].coverUrl}');

                        // Play track using global service
                        _audioService.playTrack(tracks: playlist, index: index);

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NowPlayingPage(
                              playlist: playlist,
                              startIndex: index,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFFE6F0FA),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedTrackImage(
                                imageUrl: track.coverUrl ?? '',
                                width: 55,
                                height: 55,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(track.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      )),
                                  const SizedBox(height: 4),
                                  Text(track.description ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13, color: Colors.grey)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                                color: isFavorite ? Colors.red : Colors.grey,
                              ),
                              onPressed: () async {
                                final userId = SupabaseService.client.auth.currentUser?.id ?? '';
                                await SupabaseService.toggleFavoriteTrack(userId, track.id);
                                final updatedFavs = await SupabaseService.fetchFavoriteTrackIds(userId);
                                setState(() => favoriteTrackIds = updatedFavs);
                              },
                            ),
                            const Icon(Icons.play_circle_fill, color: Color(0xFFEF1B27), size: 30),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Color(0xFFEF1B27),
        fontSize: 16,
      ),
    );
  }
}
