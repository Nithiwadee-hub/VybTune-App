import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/music_service.dart';
import '../widgets/favorite_button.dart';
import 'player_page.dart';

class AlbumPage extends StatefulWidget {
  final String albumId;
  final String albumTitle;
  final String albumArtist;
  final String artworkUrl;
  const AlbumPage({
    super.key,
    required this.albumId,
    required this.albumTitle,
    required this.albumArtist,
    required this.artworkUrl,
  });

  @override
  State<AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<AlbumPage> {
  final _music = MusicService();
  List<Track> _tracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      // iTunes ไม่มี endpoint รายการเพลงใน collection แบบเป๊ะสำหรับทุกเคส
      // เลยใช้ค้นด้วยชื่ออัลบั้ม + ศิลปินเป็นตัวอย่างแทน
      final q = '${widget.albumTitle} ${widget.albumArtist}';
      final results = await _music.searchSongs(q, limit: 25);
      if (!mounted) return;
      setState(() => _tracks = results);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            widget.artworkUrl,
            width: 84, height: 84, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 84, height: 84,
              color: const Color(0xFFECECEC),
              child: const Icon(Icons.album, size: 36),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.albumTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(widget.albumArtist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
        FavoriteButton(
          trackId: widget.albumId,
          trackName: widget.albumTitle,
          artistName: widget.albumArtist,
          artworkUrl: widget.artworkUrl,
          type: 'album',
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Album')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          header,
          const SizedBox(height: 12),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          if (!_loading && _tracks.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(child: Text('No tracks')),
            ),
          ..._tracks.map((t) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    t.artworkUrl,
                    width: 56, height: 56, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 56, height: 56,
                      color: const Color(0xFFECECEC),
                      child: const Icon(Icons.music_note),
                    ),
                  ),
                ),
                title: Text(t.trackName, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(t.artistName, maxLines: 1, overflow: TextOverflow.ellipsis),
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
              )),
        ],
      ),
    );
  }
}
