import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/favorites_service.dart';
import '../services/library_service.dart';
import '../models/song.dart';
import '../widgets/song_tile.dart';
import 'player_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late AuthService auth;
  late FavoritesService fav;
  late LibraryService lib;
  List<Song> favoriteSongs = [];
  bool loading = false;
  bool showFavorites = false;

  @override
  void initState() {
    super.initState();
    auth = Provider.of<AuthService>(context, listen: false);
    fav = Provider.of<FavoritesService>(context, listen: false);
    lib = Provider.of<LibraryService>(context, listen: false);
  }

  Future<void> loadFavorites() async {
    setState(() => loading = true);
    final user = auth.user;
    if (user == null) {
      setState(() => loading = false);
      return;
    }
    final favIds = await fav.getFavoriteSongIds(user.id);
    await lib.fetchSongs();
    setState(() {
      favoriteSongs = lib.songs.where((s) => favIds.contains(s.id)).toList();
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.user;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.black,
      ),
      body: user == null
          ? const Center(
              child:
                  Text('Chưa đăng nhập', style: TextStyle(color: Colors.white)))
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Email: ${user.email}',
                      style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('ID: ${user.id}',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    label: const Text('Xem bài hát yêu thích'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white10,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      if (!showFavorites) {
                        await loadFavorites();
                      }
                      setState(() => showFavorites = !showFavorites);
                    },
                  ),

                  const SizedBox(height: 16),

                  if (showFavorites)
                    Expanded(
                      child: loading
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : favoriteSongs.isEmpty
                              ? const Center(
                                  child: Text('Không có bài yêu thích',
                                      style: TextStyle(color: Colors.white)))
                              : ListView.builder(
                                  itemCount: favoriteSongs.length,
                                  itemBuilder: (c, i) {
                                    final s = favoriteSongs[i];
                                    return SongTile(
                                      song: s,
                                      isFavorite: true,
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PlayerScreen(song: s),
                                        ),
                                      ),
                                      onFavoriteTap: () async {
                                        await fav.toggle(s.id);
                                        await loadFavorites();
                                      },
                                    );
                                  },
                                ),
                    ),
                ],
              ),
            ),
      floatingActionButton: user != null
          ? FloatingActionButton(
              onPressed: () async {
                await auth.signOut();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
              child: const Icon(Icons.logout),
            )
          : null,
    );
  }
}
