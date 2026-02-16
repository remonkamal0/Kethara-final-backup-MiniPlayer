import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/album.dart';
import '../models/track.dart';

class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;
  static SupabaseClient get client => _client;

  static Future<List<Album>> fetchAlbums() async {
    final response = await _client.from('albums').select();
    return (response as List)
        .map((json) => Album.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Track>> fetchTracks() async {
    final response = await _client.from('tracks').select();
    return (response as List)
        .map((json) => Track.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Track>> fetchTracksByAlbumId(String albumId) async {
    final response = await _client
        .from('tracks')
        .select()
        .eq('album_id', albumId);

    return (response as List)
        .map((json) => Track.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  static Future<List<String>> fetchSliderImages() async {
    final response = await _client
        .from('sliders')
        .select('image_url')
        .order('created_at', ascending: false);

    return (response as List)
        .map((row) => row['image_url'] as String)
        .toList();
  }

  static Future<Set<String>> fetchFavoriteTrackIds(String userId) async {
    final response = await _client
        .from('favorite_tracks')
        .select('track_id')
        .eq('user_id', userId);

    return (response as List).map((e) => e['track_id'] as String).toSet();
  }

  static Future<void> toggleFavoriteTrack(String userId, String trackId) async {
    final response = await _client
        .from('favorite_tracks')
        .select()
        .eq('user_id', userId)
        .eq('track_id', trackId)
        .limit(1); // بدل maybeSingle()

    final existing = (response as List).isNotEmpty;

    if (existing) {
      await _client
          .from('favorite_tracks')
          .delete()
          .eq('user_id', userId)
          .eq('track_id', trackId);
    } else {
      await _client.from('favorite_tracks').insert({
        'user_id': userId,
        'track_id': trackId,
        'added_at': DateTime.now().toIso8601String(),
      });
    }
  }

  static Future<List<Track>> fetchTracksByIds(Set<String> ids) async {
    if (ids.isEmpty) return [];
    final response = await _client
        .from('tracks')
        .select()
        .inFilter("id", ids.toList());

    return (response as List)
        .map((json) => Track.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Track>> fetchMostPlayedTracks({int limit = 10}) async {
    final response = await _client
        .from('most_played_tracks')
        .select('track_id')
        .limit(limit);

    final ids = (response as List)
        .map((row) => row['track_id'] as String)
        .toSet();

    return fetchTracksByIds(ids);
  }
}
