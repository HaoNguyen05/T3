import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/library_service.dart';
import '../services/player_service.dart';
import '../services/favorites_service.dart';
import '../services/auth_service.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';
import '../screens/player_screen.dart';
import '../screens/search_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  final searchCtrl = TextEditingController();
  bool _isDarkMode = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final lib = Provider.of<LibraryService>(context, listen: false);
      final auth = Provider.of<AuthService>(context, listen: false);
      final fav = Provider.of<FavoritesService>(context, listen: false);

      await lib.fetchGenres();
      await lib.fetchSongs();
      if (auth.userId != null) fav.setUser(auth.userId!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lib = Provider.of<LibraryService>(context);
    final player = Provider.of<PlayerService>(context);
    final fav = Provider.of<FavoritesService>(context);

    final bgColor = _isDarkMode ? const Color(0xFF121212) : Colors.white;
    final textColor = _isDarkMode ? Colors.white : Colors.black87;
    final subText = _isDarkMode ? Colors.white70 : Colors.black54;
    final sidebarBg = _isDarkMode ? const Color(0xFF070707) : Colors.grey[900];

    // Nội dung tab Home
    Widget homeContent = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header với greeting
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Xin chào!',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Khám phá nhạc của bạn',
                    style: TextStyle(color: subText, fontSize: 14),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      _isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      color: textColor,
                    ),
                    onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(
                    radius: 20,
                    backgroundImage:
                        NetworkImage('https://i.pravatar.cc/150?img=3'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Đề xuất (Featured songs)
          if (lib.songs.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bài hát được yêu thích',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: lib.songs.length.clamp(0, 8),
                    itemBuilder: (_, i) {
                      final s = lib.songs[i];
                      return GestureDetector(
                        onTap: () {
                          player.play(s);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PlayerScreen(song: s),
                            ),
                          );
                        },
                        child: Container(
                          width: 180,
                          margin: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            color: _isDarkMode
                                ? const Color(0xFF181818)
                                : Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 8,
                              )
                            ],
                          ),
                          child: Stack(
                            children: [
                              // Album cover
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: s.coverUrl != null
                                    ? Image.network(
                                        s.coverUrl!,
                                        width: 180,
                                        height: 200,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 180,
                                        height: 200,
                                        color: Colors.grey,
                                      ),
                              ),
                              // Gradient overlay
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.7),
                                    ],
                                  ),
                                ),
                              ),
                              // Song info
                              Positioned(
                                bottom: 12,
                                left: 12,
                                right: 12,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      s.artist ?? 'Unknown',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),

          // Bài hát theo thể loại
          if (lib.genres.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...lib.genres.map((genre) {
                  final genreSongs =
                      lib.songs.where((s) => s.genreId == genre.id).toList();
                  if (genreSongs.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        genre.name,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...genreSongs.map((s) {
                        final isFav = fav.contains(s.id);
                        return SongTile(
                          song: s,
                          isFavorite: isFav,
                          onTap: () {
                            player.play(s);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlayerScreen(song: s),
                              ),
                            );
                          },
                          onFavoriteTap: () => fav.toggle(s.id),
                        );
                      }),
                      const SizedBox(height: 28),
                    ],
                  );
                }).toList(),
              ],
            ),
        ],
      ),
    );

    // Tab Explore → Search
    Widget searchContent = SearchScreen(isDarkMode: _isDarkMode);

    // Tab Profile
    Widget profileContent = const ProfileScreen();

    // Danh sách nội dung
    final List<Widget> tabContents = [
      homeContent,
      searchContent,
      profileContent
    ];

    // Desktop Layout (với sidebar)
    Widget desktopLayout = Row(
      children: [
        // Sidebar
        Container(
          width: 250,
          color: sidebarBg,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo
              Row(
                children: [
                  const Icon(
                    Icons.music_note,
                    color: Colors.deepPurple,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'NgheNhac',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Navigation items
              _buildSidebarItem(0, Icons.home, 'Trang chủ'),
              _buildSidebarItem(1, Icons.search, 'Tìm kiếm'),
              _buildSidebarItem(2, Icons.person, 'Tài khoản'),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Divider(color: Colors.white12),
              ),
            ],
          ),
        ),

        // Main content
        Expanded(
          child: Container(
            color: bgColor,
            child: tabContents[_currentTab],
          ),
        ),
      ],
    );

    // Mobile Layout
    Widget mobileLayout = Scaffold(
      backgroundColor: bgColor,
      body: tabContents[_currentTab],
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          BottomNavigationBar(
            backgroundColor: bgColor,
            selectedItemColor: Colors.deepPurple,
            unselectedItemColor: subText,
            currentIndex: _currentTab,
            onTap: (idx) => setState(() => _currentTab = idx),
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home), label: 'Trang chủ'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.search), label: 'Tìm kiếm'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.person), label: 'Tài khoản'),
            ],
          ),
        ],
      ),
    );

    // Chọn layout dựa vào kích thước màn hình
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 900) {
          return Scaffold(
            backgroundColor: bgColor,
            body: desktopLayout,
            bottomNavigationBar: const MiniPlayer(),
          );
        }
        return mobileLayout;
      },
    );
  }

  Widget _buildSidebarItem(int index, IconData icon, String label) {
    final isActive = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.deepPurple.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? Colors.deepPurple : Colors.white70,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white70,
                fontSize: 16,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
