import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/color_managers.dart';
import '../models/track.dart';
import '../data/supabase_service.dart';
import '../Now_Playing_Screen/NowPlayingPage.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Track> favoriteTracks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFavoriteTracks();
  }

  Future<void> loadFavoriteTracks() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final favIds = await SupabaseService.fetchFavoriteTrackIds(userId);
    final fetchedTracks = await SupabaseService.fetchTracksByIds(favIds);

    setState(() {
      favoriteTracks = fetchedTracks;
      isLoading = false;
    });
  }

  Future<void> removeFromFavorites(String trackId) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    await SupabaseService.toggleFavoriteTrack(userId, trackId);
    await loadFavoriteTracks();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: ColorManagers.kWhite,
      appBar: AppBar(
        title: const Text(
          'الترانيم المفضلة',
          style: TextStyle(
              color: ColorManagers.kWhite,
              fontSize: 20,
              fontWeight: FontWeight.bold),
        ),
        backgroundColor: ColorManagers.kBlue,
        centerTitle: true,
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : favoriteTracks.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Lottie.asset(
                  'assets/images/logo_kids.json',
                  height: isTablet ? 400 : 250,
                  width: isTablet ? 400 : 250,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'No favorite tracks yet!',
                style: TextStyle(fontSize: 16),
              )
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 10),
          itemCount: favoriteTracks.length,
          itemBuilder: (context, index) {
            final track = favoriteTracks[index];
            return Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Card(
                color:  ColorManagers.kLightBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 4,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: ClipOval(
                    child: Image.network(
                      track.coverUrl ?? '',
                      width: isTablet ? 70 : 50,
                      height: isTablet ? 70 : 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    track.title,
                    style: TextStyle(
                      fontSize: isTablet ? 20 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    track.description ?? 'Unknown Album',
                    style: TextStyle(fontSize: isTablet ? 16 : 12),
                  ),
                  trailing: Wrap(
                    spacing: 12,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.favorite,
                            color: ColorManagers.kRed),
                        onPressed: () => removeFromFavorites(track.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.play_circle_fill,
                            color: ColorManagers.kRed),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NowPlayingPage(
                                playlist: favoriteTracks
                                    .map((t) => {
                                  'id': t.id,
                                  'title': t.title,
                                  'description':
                                  t.description ?? 'Unknown Album',
                                  'imageUrl': t.coverUrl ?? '',
                                  'lyrics': t.lyrics ?? '',
                                  'audioUrl': t.audioUrl,
                                })
                                    .toList(),
                                startIndex: index,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NowPlayingPage(
                          playlist: favoriteTracks
                              .map((t) => {
                            'id': t.id,
                            'title': t.title,
                            'description':
                            t.description ?? 'Unknown Album',
                            'imageUrl': t.coverUrl ?? '',
                            'lyrics': t.lyrics ?? '',
                            'audioUrl': t.audioUrl,
                          })
                              .toList(),
                          startIndex: index,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
