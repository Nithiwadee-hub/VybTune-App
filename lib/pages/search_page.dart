import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../models/track.dart';
import '../services/music_service.dart';
import 'player_page.dart';
import 'artist_page.dart';
import '../widgets/favorite_button.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initialQuery});
  final String? initialQuery;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  final _q = TextEditingController();
  final _music = MusicService();
  final _player = AudioPlayer();

  late TabController _tab;

  List<Track> _songs = [];
  List<Artist> _artists = [];

  List<Track> _recSongs = [];
  List<Artist> _recArtists = [];

  bool _loading = false;
  bool _loadingRec = true;
  String? _playingId;

  late stt.SpeechToText _speech;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() {
      if (!_tab.indexIsChanging &&
          _q.text.trim().isNotEmpty &&
          ((_tab.index == 0 && _songs.isEmpty) ||
              (_tab.index == 1 && _artists.isEmpty))) {
        _run();
      }
    });
    _loadRecommendations();

    // ถ้ามีค่า initialQuery จากหน้า Find → ค้นหาเลย
    final q = widget.initialQuery?.trim();
    if (q != null && q.isNotEmpty) {
      _q.text = q;
      Future.microtask(() => _run(q));
    }
  }

  Future<void> _loadRecommendations() async {
    setState(() => _loadingRec = true);
    try {
      final recSongs = await _music.trending(limit: 24);
      final seeds = [
        'Thai artist 2025',
        'ศิลปินไทย มาแรง',
        'Thai indie artist',
        'Thai pop artist',
      ];
      final lists = await Future.wait(
        seeds.map((s) => _music.searchArtists(s, limit: 15)),
      );
      final map = <String, Artist>{};
      for (final l in lists) {
        for (final a in l) {
          map[a.artistId] = a;
        }
      }
      if (!mounted) return;
      setState(() {
        _recSongs = recSongs.take(12).toList();
        _recArtists = map.values.take(20).toList();
      });
    } finally {
      if (mounted) setState(() => _loadingRec = false);
    }
  }

  Future<void> _run([String? text]) async {
    final query = (text ?? _q.text).trim();
    if (query.isEmpty) {
      setState(() {
        _songs = [];
        _artists = [];
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _music.searchSongs(query, limit: 30),
        _music.searchArtists(query, limit: 30),
      ]);
      if (!mounted) return;
      setState(() {
        _songs = results[0] as List<Track>;
        _artists = results[1] as List<Artist>;
      });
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
    var url = t.previewUrl ?? await _music.lookupPreview(t.trackId);
    if (url == null || url.isEmpty) return;
    await _player.play(UrlSource(url));
    setState(() => _playingId = t.trackId);
  }

  Future<void> _voiceSearch() async {
    final ok = await _speech.initialize();
    if (!ok) return;
    _listening = true;
    setState(() {});
    String heardText = '';
    await _speech.listen(
        onResult: (res) {
          heardText = res.recognizedWords.trim();
        },
        localeId: 'th_TH');

    await Future.delayed(const Duration(seconds: 3));
    await _speech.stop();
    _listening = false;
    setState(() {});

    if (heardText.isEmpty) return;
    String q = heardText;
    if (q.startsWith('เล่น ')) q = q.substring(4);
    if (q.startsWith('ค้นหา ')) q = q.substring(6);
    _q.text = q;
    await _run(q);

    if (heardText.startsWith('เล่น ') && _songs.isNotEmpty) {
      await _togglePreview(_songs.first);
    }
  }

  @override
  void dispose() {
    _q.dispose();
    _player.dispose();
    _tab.dispose();
    super.dispose();
  }

  bool get _isSearching => _q.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    const headerBg = Color(0xFFE5E3E3);
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: headerBg,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('VybTune',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _q,
                        textInputAction: TextInputAction.search,
                        onChanged: (v) => setState(() {}),
                        onSubmitted: _run,
                        decoration: InputDecoration(
                          hintText: 'Search your song or artist',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _voiceSearch,
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _listening ? Icons.mic : Icons.mic_none,
                          color: _listening ? Colors.red : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TabBar(
                  controller: _tab,
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.black54,
                  indicatorColor: Colors.black87,
                  tabs: const [Tab(text: 'Songs'), Tab(text: 'Artists')],
                ),
              ],
            ),
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _isSearching
                    ? _SongsList(
                        songs: _songs,
                        playingId: _playingId,
                        onPreview: _togglePreview,
                      )
                    : _RecommendedSongs(
                        loading: _loadingRec,
                        songs: _recSongs,
                        playingId: _playingId,
                        onPreview: _togglePreview,
                      ),
                _isSearching
                    ? _ArtistsList(artists: _artists, music: _music)
                    : _RecommendedArtists(
                        loading: _loadingRec,
                        artists: _recArtists,
                        music: _music,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Song List ----------------
class _SongsList extends StatelessWidget {
  final List<Track> songs;
  final String? playingId;
  final Future<void> Function(Track) onPreview;
  const _SongsList(
      {required this.songs, required this.playingId, required this.onPreview});

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) return const Center(child: Text('No songs'));
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: songs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final t = songs[i];
        final isPlaying = playingId == t.trackId;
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
          title:
              Text(t.trackName, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle:
              Text(t.artistName, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FavoriteButton(
                trackId: t.trackId,
                trackName: t.trackName,
                artistName: t.artistName,
                artworkUrl: t.artworkUrl,
                type: 'song',
              ),
              IconButton(
                tooltip: 'Preview 30s',
                icon: Icon(isPlaying
                    ? Icons.stop_circle_rounded
                    : Icons.play_arrow_rounded),
                onPressed: () => onPreview(t),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PlayerPage(track: t)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------- Recommended Songs ----------------
class _RecommendedSongs extends StatelessWidget {
  final bool loading;
  final List<Track> songs;
  final String? playingId;
  final Future<void> Function(Track) onPreview;
  const _RecommendedSongs(
      {required this.loading,
      required this.songs,
      required this.playingId,
      required this.onPreview});

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (songs.isEmpty) return const Center(child: Text('No recommendations'));
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text('Recommended Songs',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        ...songs.map((t) {
          final isPlaying = playingId == t.trackId;
          return ListTile(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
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
            title:
                Text(t.trackName, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(t.artistName,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FavoriteButton(
                  trackId: t.trackId,
                  trackName: t.trackName,
                  artistName: t.artistName,
                  artworkUrl: t.artworkUrl,
                  type: 'song',
                ),
                IconButton(
                  icon: Icon(isPlaying
                      ? Icons.stop_circle_rounded
                      : Icons.play_arrow_rounded),
                  onPressed: () => onPreview(t),
                ),
              ],
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PlayerPage(track: t)),
            ),
          );
        }),
      ],
    );
  }
}

// ---------------- Artist List ----------------
class _ArtistsList extends StatelessWidget {
  final List<Artist> artists;
  final MusicService music;
  const _ArtistsList({required this.artists, required this.music});

  @override
  Widget build(BuildContext context) {
    if (artists.isEmpty) return const Center(child: Text('No artists'));
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: artists.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final a = artists[i];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              width: 56,
              height: 56,
              child: FutureBuilder<String?>(
                future: music.fetchArtistArtwork(a.artistId),
                builder: (context, snap) {
                  final url = snap.data;
                  if (url != null && url.isNotEmpty) {
                    return Image.network(url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.person));
                  }
                  return const Icon(Icons.person);
                },
              ),
            ),
          ),
          title:
              Text(a.artistName, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: FavoriteButton(
            trackId: a.artistId,
            trackName: a.artistName,
            artistName: 'Artist',
            artworkUrl: '',
            type: 'artist',
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ArtistPage(artistId: a.artistId, artistName: a.artistName),
            ),
          ),
        );
      },
    );
  }
}

// ---------------- Recommended Artists ----------------
class _RecommendedArtists extends StatelessWidget {
  final bool loading;
  final List<Artist> artists;
  final MusicService music;
  const _RecommendedArtists(
      {required this.loading, required this.artists, required this.music});

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (artists.isEmpty) return const Center(child: Text('No recommendations'));
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text('Recommended Artists',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        ...artists.map((a) => ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: FutureBuilder<String?>(
                    future: music.fetchArtistArtwork(a.artistId),
                    builder: (context, snap) {
                      final url = snap.data;
                      if (url != null && url.isNotEmpty) {
                        return Image.network(url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.person));
                      }
                      return const Icon(Icons.person);
                    },
                  ),
                ),
              ),
              title: Text(a.artistName,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: FavoriteButton(
                trackId: a.artistId,
                trackName: a.artistName,
                artistName: 'Artist',
                artworkUrl: '',
                type: 'artist',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ArtistPage(
                    artistId: a.artistId,
                    artistName: a.artistName,
                  ),
                ),
              ),
            )),
      ],
    );
  }
}
