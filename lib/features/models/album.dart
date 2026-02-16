class Album {
  final String id;
  final String title;
  final String? coverUrl;
  final int? albumYear;
  final int? numberOfSongs;

  Album({
    required this.id,
    required this.title,
    this.coverUrl,
    this.albumYear,
    this.numberOfSongs,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id'],
      title: json['title'],
      coverUrl: json['cover_url'],
      albumYear: json['album_year'],
      numberOfSongs: json['number_of_songs'],
    );
  }
}

