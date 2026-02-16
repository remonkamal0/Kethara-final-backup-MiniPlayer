import 'package:flutter/material.dart';
import '../../core/constants/color_managers.dart';
import '../../core/constants/height_values_managers.dart';
import '../../core/constants/radius_values_managers.dart';
import '../../core/constants/strings_values_managers.dart';
import '../Album_Details_Screen/AlbumDetailsPage.dart';
import '../data/supabase_service.dart';
import '../models/album.dart';

class AlbumsScreen extends StatefulWidget {
  const AlbumsScreen({super.key});

  @override
  State<AlbumsScreen> createState() => _AlbumsScreenState();
}

class _AlbumsScreenState extends State<AlbumsScreen> {
  List<Album> albums = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAlbums();
  }

  Future<void> loadAlbums() async {
    final fetchedAlbums = await SupabaseService.fetchAlbums();
    setState(() {
      albums = fetchedAlbums;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    int crossAxisCount = 2;
    if (screenWidth > 600) crossAxisCount = 3;
    if (screenWidth > 900) crossAxisCount = 4;

    return Scaffold(
      backgroundColor: ColorManagers.kWhite,
      appBar: AppBar(
        title: const Text(
          StringsValuesManagers.AlbumTitle,
          style: TextStyle(
            color: ColorManagers.kWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: ColorManagers.kBlue,
        elevation: 0,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          itemCount: albums.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.75,
          ),
          itemBuilder: (context, index) {
            final album = albums[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AlbumDetailsPage(
                      albumId: album.id,
                      title: album.title,
                      imageUrl: album.coverUrl ?? '',
                    ),
                  ),
                );
              },
              child: buildAlbumCard(
                imageUrl: album.coverUrl ?? '',
                title: album.title,
                subtitle: album.albumYear?.toString() ?? '',
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildAlbumCard({
    required String imageUrl,
    required String title,
    required String subtitle,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                imageUrl,
                height: constraints.maxHeight,
                width: constraints.maxWidth,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: ColorManagers.kblack12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ColorManagers.kBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: HeightValuesManagers.h4),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ColorManagers.kblack87,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: RadiusValuesManager.r14,
                      backgroundColor: ColorManagers.kRed,
                      child: const Icon(
                        Icons.play_arrow,
                        size: 18,
                        color: ColorManagers.kWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
