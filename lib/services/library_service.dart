import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/song.dart';
import '../models/genre.dart';

class LibraryService extends ChangeNotifier {
  final _client = Supabase.instance.client;
  List<Song> songs = [];
  List<Genre> genres = [];

  Future<void> fetchGenres() async {
    try {
      final res = await _client.from('genres').select().order('name');
      genres = (res as List)
          .map((e) => Genre.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      notifyListeners();
      if (kDebugMode) print(' Loaded ${genres.length} genres');
    } catch (e) {
      if (kDebugMode) print(' fetchGenres error: $e');
    }
  }

  Future<void> fetchSongs({String? genreId}) async {
    try {
      print('Fetching songs... genreId=$genreId');

      dynamic res;
      if (genreId != null && genreId.isNotEmpty) {
        res = await _client
            .from('songs')
            .select()
            .eq('genre_id', genreId)
            .order('title', ascending: true)
            .limit(1000);
      } else {
        res = await _client
            .from('songs')
            .select()
            .order('title', ascending: true)
            .limit(1000);
      }

      songs = (res as List)
          .map((e) => Song.fromMap(Map<String, dynamic>.from(e)))
          .toList();

      print('Loaded ${songs.length} songs');
      notifyListeners();
    } catch (e) {
      print('fetchSongs error: $e');
    }
  }

  Future<void> search(String q) async {
    try {
      if (q.trim().isEmpty) {
        await fetchSongs();
        return;
      }

      final pattern = '%${q.trim()}%';
      final res = await _client
          .from('songs')
          .select()
          .or('title.ilike.$pattern,artist.ilike.$pattern')
          .limit(1000);

      songs = (res as List)
          .map((e) => Song.fromMap(Map<String, dynamic>.from(e)))
          .toList();

      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('search error: $e');
    }
  }

  Future<Song?> getSongById(String id) async {
    try {
      final res = await _client.from('songs').select().eq('id', id).single();
      return Song.fromMap(Map<String, dynamic>.from(res));
    } catch (e) {
      if (kDebugMode) print(' getSongById error: $e');
      return null;
    }
  }
}
