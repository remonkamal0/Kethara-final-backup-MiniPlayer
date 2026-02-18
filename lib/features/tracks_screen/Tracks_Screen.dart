import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/color_managers.dart';
import '../Now_Playing_Screen/NowPlayingPage.dart';
import '../models/track.dart';
import '../data/supabase_service.dart';

class TracksScreen extends StatefulWidget {
  const TracksScreen({super.key});

  @override
  State<TracksScreen> createState() => _TracksScreenState();
}

class _TracksScreenState extends State<TracksScreen> {
  List<Track> allTracks = [];
  List<Track> filteredTracks = [];
  Set<String> favoriteTracks = {};
  bool isLoading = true;
  bool isRandomOrder = false;
  String searchQuery = '';

  String _normalizeArabicForSort(String input) {
    var s = input.trim();

    // Remove Arabic diacritics & tatweel
    s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');

    // Normalize common Arabic letter variants
    s = s
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ئ', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ة', 'ه');

    return s.toLowerCase();
  }

  int _arabicTitleCompare(Track a, Track b) {
    final aKey = _normalizeArabicForSort(a.title);
    final bKey = _normalizeArabicForSort(b.title);
    final c = aKey.compareTo(bKey);
    if (c != 0) return c;
    return a.title.compareTo(b.title);
  }

  @override
  void initState() {
    super.initState();
    loadTracks();
    loadFavorites();
  }

  Future<void> loadTracks() async {
    final fetched = await SupabaseService.fetchTracks();
    if (isRandomOrder) {
      fetched.shuffle();
    } else {
      fetched.sort(_arabicTitleCompare);
    }
    if (!mounted) return;
    setState(() {
      allTracks = fetched;
      filteredTracks = fetched;
      isLoading = false;
    });
  }

  Future<void> loadFavorites() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;
    final favIds = await SupabaseService.fetchFavoriteTrackIds(userId);
    if (!mounted) return;
    setState(() {
      favoriteTracks = favIds.toSet();
    });
  }

  Future<void> toggleFavorite(String trackId) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    await SupabaseService.toggleFavoriteTrack(userId, trackId);
    if (!mounted) return;
    setState(() {
      if (favoriteTracks.contains(trackId)) {
        favoriteTracks.remove(trackId);
      } else {
        favoriteTracks.add(trackId);
      }
    });
  }

  void filterTracks(String query) {
    final results = allTracks.where((track) {
      final title = track.title.toLowerCase();
      return title.contains(query.toLowerCase());
    }).toList();

    results.sort(_arabicTitleCompare);

    setState(() {
      searchQuery = query;
      filteredTracks = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: ColorManagers.kBlue,
        title: const Text(
          'الترانيم',
          style: TextStyle(
            color: ColorManagers.kWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      resizeToAvoidBottomInset: true, // ✅ دي أهم سطر
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('ترتيب التراكات',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                ToggleButtons(
                  isSelected: [isRandomOrder, !isRandomOrder],
                  onPressed: (index) {
                    setState(() {
                      isRandomOrder = index == 0;
                      isLoading = true;
                    });
                    loadTracks();
                  },
                  borderRadius: BorderRadius.circular(8),
                  selectedColor: Colors.white,
                  fillColor: ColorManagers.kRed,
                  color: Colors.black,
                  constraints: const BoxConstraints(
                      minWidth: 70, minHeight: 36),
                  children: const [
                    Text('عشوائي'),
                    Text('أبجدي'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                hintText: 'ابحث باسم الترنيمة...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: filterTracks,
            ),
            const SizedBox(height: 12),
            ...filteredTracks.map((track) {
              final isFav = favoriteTracks.contains(track.id);
              final index = filteredTracks.indexOf(track);

              return Column(
                children: [
                  Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                NowPlayingPage(
                                  playlist: filteredTracks.map((t) =>
                                  {
                                    'id': t.id,
                                    'title': t.title,
                                    'description': t.description ??
                                        'Unknown Album',
                                    'imageUrl': t.coverUrl ?? '',
                                    'lyrics': t.lyrics ?? '',
                                    'audioUrl': t.audioUrl,
                                  }).toList(),
                                  startIndex: index,
                                ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                track.coverUrl ?? '',
                                width: isTablet ? 70 : 60,
                                height: isTablet ? 70 : 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    track.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: isTablet ? 18 : 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    track.description ?? 'Unknown Album',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: isTablet ? 14 : 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.red : Colors.grey,
                              ),
                              onPressed: () => toggleFavorite(track.id),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.play_circle_fill,
                                size: 28,
                                color: ColorManagers.kRed,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        NowPlayingPage(
                                          playlist: filteredTracks.map((t) =>
                                          {
                                            'id': t.id,
                                            'title': t.title,
                                            'description': t.description ??
                                                'Unknown Album',
                                            'imageUrl': t.coverUrl ?? '',
                                            'lyrics': t.lyrics ?? '',
                                            'audioUrl': t.audioUrl,
                                          }).toList(),
                                          startIndex: index,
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
                  const SizedBox(height: 12),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}