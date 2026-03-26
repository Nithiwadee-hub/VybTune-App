import 'dart:async';
import 'package:flutter/material.dart';

import '../models/track.dart';
import '../services/lyrics_service.dart';
import '../widgets/favorite_button.dart';

class PlayerPage extends StatefulWidget {
  final Track track;
  const PlayerPage({super.key, required this.track});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  String? lyrics;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final result = await LyricsService().fetchLyrics(
        artist: widget.track.artistName,
        title: widget.track.trackName,
      );
      if (!mounted) return;
      setState(() => lyrics = result);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.track;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          t.trackName,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          FavoriteButton(
            trackId: t.trackId,
            trackName: t.trackName,
            artistName: t.artistName,
            artworkUrl: t.artworkUrl,
            type: 'song',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header (Artwork + Artist)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: t.artworkUrl.isEmpty
                    ? Container(
                        width: 72,
                        height: 72,
                        color: const Color(0xFFECECEC),
                        child: const Icon(Icons.music_note, size: 32),
                      )
                    : Image.network(
                        t.artworkUrl,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 72,
                          height: 72,
                          color: const Color(0xFFECECEC),
                          child: const Icon(Icons.music_note, size: 32),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  t.artistName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Lyrics Section
          Row(
            children: [
              Text('Lyrics', style: Theme.of(context).textTheme.titleMedium),
              if (_loading) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _loading
                ? 'กำลังค้นหาเนื้อเพลง...'
                : (lyrics?.trim().isNotEmpty == true
                    ? lyrics!
                    : 'ยังไม่มีเนื้อเพลงสำหรับเพลงนี้'),
          ),
        ],
      ),
    );
  }
}
