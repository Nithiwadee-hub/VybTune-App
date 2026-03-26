import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/music_service.dart';
import 'player_page.dart';
import 'album_page.dart';
import 'search_page.dart';
import '../widgets/favorite_button.dart';

class HomeTab extends StatefulWidget {
  final VoidCallback onMenu; // สำหรับเปิด Drawer
  const HomeTab({super.key, required this.onMenu});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _music = MusicService();
  final _player = AudioPlayer();

  List<Track> _trending = [];
  List<Track> _popular = [];
  String? _playingId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final t = await _music.trending(limit: 24);
      final p = await _music.popularAlbums(limit: 24);
      if (!mounted) return;
      setState(() {
        _trending = t.take(9).toList();
        _popular = p.take(9).toList();
      });
    } catch (_) {
      if (mounted) {
        _trending = [];
        _popular = [];
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _togglePreview(Track t) async {
    if (_playingId == t.trackId) {
      await _player.stop();
      setState(() => _playingId = null);
      return;
    }
    final url = t.previewUrl;
    if (url == null || url.isEmpty) return;

    await _player.play(UrlSource(url));
    setState(() => _playingId = t.trackId);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Header เทาโค้ง + ปุ่มเมนู + ช่อง search
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFD9D9D9),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: widget.onMenu,
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.menu, size: 22),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'VybTune',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: 'Search your song',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SearchPage()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          if (_loading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            ),

          const _SectionHeader(title: 'Trending', subtitle: 'Trending right now'),
          _TracksGrid(
            items: _trending,
            playingId: _playingId,
            onPreview: _togglePreview,
          ),

          const _SectionHeader(title: 'Popular album', subtitle: 'Hot albums'),
          _TracksGrid(
            items: _popular,
            playingId: _playingId,
            onPreview: _togglePreview,
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Row(
          children: [
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 10),
            Text(
              subtitle,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _TracksGrid extends StatelessWidget {
  final List<Track> items;
  final String? playingId;
  final Future<void> Function(Track) onPreview;

  const _TracksGrid({
    required this.items,
    required this.playingId,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox(height: 8));
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final t = items[index];
            final isPlaying = playingId == t.trackId;
            final hasPreview = (t.previewUrl ?? '').isNotEmpty;

            return InkWell(
              onTap: () {
                if (!hasPreview) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AlbumPage(
                        albumId: t.trackId,
                        albumTitle: t.trackName,
                        albumArtist: t.artistName,
                        artworkUrl: t.artworkUrl,
                      ),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PlayerPage(track: t)),
                  );
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              t.artworkUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFFECECEC),
                                child: const Icon(Icons.music_note, size: 32),
                              ),
                            ),
                          ),
                        ),
                        // ❤️ ปุ่ม Favorite
                        Positioned(
                          left: 6,
                          top: 6,
                          child: FavoriteButton(
                            trackId: t.trackId,
                            trackName: t.trackName,
                            artistName: t.artistName,
                            artworkUrl: t.artworkUrl,
                            type: hasPreview ? 'song' : 'album',
                          ),
                        ),
                        if (hasPreview)
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child: InkWell(
                              onTap: () => onPreview(t),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black87.withOpacity(0.85),
                                ),
                                child: Icon(
                                  isPlaying
                                      ? Icons.stop_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.trackName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    t.artistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54, fontSize: 11),
                  ),
                ],
              ),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }
}
