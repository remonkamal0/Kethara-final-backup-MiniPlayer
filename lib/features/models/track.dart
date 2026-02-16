class Track {
  final String id;
  final String title;
  final String? description;
  final String? coverUrl;
  final String audioUrl;
  final String albumId;
  final String? albumName; // ✅ added to hold album name
  final String? artist;
  final String? lyrics;

  Track({
    required this.id,
    required this.title,
    required this.audioUrl,
    required this.albumId,
    this.description,
    this.coverUrl,
    this.albumName,
    this.artist,
    this.lyrics,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id'],
      title: json['title'],
      audioUrl: json['audio_url'],
      albumId: json['album_id'],
      description: json['description'],
      coverUrl: json['cover_url'],
      albumName: json['album_name'],
      artist: json['artist'],
      lyrics: json['lyrics'],
    );
  }
}
