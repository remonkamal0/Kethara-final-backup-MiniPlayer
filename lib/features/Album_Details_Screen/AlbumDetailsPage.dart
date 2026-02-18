import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/color_managers.dart';
import '../../core/constants/height_values_managers.dart';
import '../../core/constants/radius_values_managers.dart';
import '../Now_Playing_Screen/NowPlayingPage.dart';
import '../models/track.dart';
import '../data/supabase_service.dart';

class AlbumDetailsPage extends StatefulWidget {
  final String albumId;
  final String title;
  final String imageUrl;

  const AlbumDetailsPage({
    super.key,
    required this.albumId,
    required this.title,
    required this.imageUrl,
  });

  @override
  State<AlbumDetailsPage> createState() => _AlbumDetailsPageState();
}

class _AlbumDetailsPageState extends State<AlbumDetailsPage> {
  List<Track> tracks = [];
  Set<String> favoriteTrackIds = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTracks();
  }

  Future<void> loadTracks() async {
    final fetchedTracks = await SupabaseService.fetchTracksByAlbumId(widget.albumId);
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId != null) {
      final favIds = await SupabaseService.fetchFavoriteTrackIds(userId);
      setState(() => favoriteTrackIds = favIds);
    }

    setState(() {
      tracks = fetchedTracks;
      isLoading = false;
    });
  }

  void toggleFavorite(String trackId) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    await SupabaseService.toggleFavoriteTrack(userId, trackId);
    final updatedFavs = await SupabaseService.fetchFavoriteTrackIds(userId);
    setState(() => favoriteTrackIds = updatedFavs);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManagers.kWhite,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: ColorManagers.kBlue,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: ColorManagers.kWhite,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: ColorManagers.kWhite),
          onPressed: () => Navigator.of(context).pop(),
        ),      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [
            CircleAvatar(
              radius: RadiusValuesManager.r60,
              backgroundImage: NetworkImage(widget.imageUrl),
            ),
            const SizedBox(height: HeightValuesManagers.h12),
            Text(
              widget.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: ColorManagers.kRed,
              ),
            ),
            const SizedBox(height:HeightValuesManagers.h4),
            Text(
              '${tracks.length} ترنيمة',
              style: const TextStyle(color: ColorManagers.kGrey, fontSize: 14),
            ),
            const SizedBox(height: HeightValuesManagers.h16),
            Expanded(
              child: ListView.separated(
                itemCount: tracks.length,
                separatorBuilder: (_, __) => SizedBox(height: HeightValuesManagers.h10),
                itemBuilder: (context, index) {
                  final track = tracks[index];
                  final isFav = favoriteTrackIds.contains(track.id);

                  return Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(RadiusValuesManager.r12),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NowPlayingPage(
                              playlist: tracks.map((t) => {
                                'id': t.id,
                                'title': t.title,
                                'description': t.description ?? '',
                                'image': t.coverUrl ?? '',
                                'imageUrl': t.coverUrl ?? '',
                                'artist': t.artist ?? 'Unknown Artist',
                                'audioUrl': t.audioUrl,
                                'lyrics': t.lyrics ?? '',
                              }).toList(),
                              startIndex: index,
                            ),
                          ),
                        );
                      },
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(RadiusValuesManager.r12),
                      ),
                      tileColor: Colors.white,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(RadiusValuesManager.r8),
                        child: Image.network(
                          track.coverUrl ?? '',
                          width: 55,
                          height: 55,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        track.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        track.description ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ?  ColorManagers.kRed : ColorManagers.kGrey,
                            ),
                            onPressed: () => toggleFavorite(track.id),
                          ),
                           Icon(Icons.play_circle_fill, color: ColorManagers.kRed, size: 30),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
