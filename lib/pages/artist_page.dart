import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/music_service.dart';
import '../widgets/favorite_button.dart';
import 'player_page.dart';

class ArtistPage extends StatefulWidget {
  final String artistId;
  final String artistName;
  const ArtistPage({super.key, required this.artistId, required this.artistName});

  @override
  State<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<ArtistPage> {
  final _music = MusicService();
  List<Track> _top = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await _music.topSongsByArtist(widget.artistId, limit: 30);
      if (!mounted) return;
      setState(() => _top = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.artistName, overflow: TextOverflow.ellipsis),
        actions: [
          FavoriteButton(
            trackId: widget.artistId,
            trackName: widget.artistName,
            artistName: 'Artist',
            artworkUrl: '',
            type: 'artist',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _top.isEmpty
              ? const Center(child: Text('No songs'))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _top.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final t = _top[i];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          t.artworkUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 56,
                            height: 56,
                            color: const Color(0xFFECECEC),
                            child: const Icon(Icons.music_note),
                          ),
                        ),
                      ),
                      title: Text(t.trackName,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(t.artistName,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: FavoriteButton(
                        trackId: t.trackId,
                        trackName: t.trackName,
                        artistName: t.artistName,
                        artworkUrl: t.artworkUrl,
                        type: 'song',
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PlayerPage(track: t)),
                      ),
                    );
                  },
                ),
    );
  }
}
