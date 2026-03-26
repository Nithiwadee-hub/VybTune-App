import 'dart:convert';
import 'package:flutter/foundation.dart'; // สำหรับ kIsWeb
import 'package:http/http.dart' as http;
import '../models/track.dart';

class Artist {
  final String artistId;
  final String artistName;
  final String? artworkUrl;
  Artist({required this.artistId, required this.artistName, this.artworkUrl});
}

class MusicService {
  // ถ้าเป็นเว็บให้ใช้ proxy, ถ้าเป็น native ยิงตรง
  static const _proxyBase = String.fromEnvironment(
    'VYBTUNE_PROXY_BASE',
    defaultValue: 'http://localhost:8787', // เปลี่ยนตอน deploy
  );
  static String get _itunesBase =>
      kIsWeb ? '$_proxyBase/itunes' : 'https://itunes.apple.com';

  // ---------- iTunes Search (RAW) ----------
  Future<List<Map<String, dynamic>>> _itunesSearchRaw(
    String query, {
    int limit = 25,
    String country = 'TH',
    String lang = 'th_th',
  }) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    final url = Uri.parse(
      '$_itunesBase/search'
      '?term=${Uri.encodeQueryComponent(q)}'
      '&media=music&entity=song'
      '&country=$country&lang=$lang'
      '&limit=$limit',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception('Search failed (${res.statusCode})');
    }
    final data =
        json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final List results = (data['results'] as List?) ?? [];
    return results.map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  /// ค้นหาเพลงทั่วไป (ใช้ในหน้า Search)
  Future<List<Track>> searchSongs(String query, {int limit = 25}) async {
    final items = await _itunesSearchRaw(query, limit: limit);
    return items.map((e) => Track.fromItunes(e)).toList();
  }

  // ---------- ฟีดหน้า Home: ไทยล้วน + ใหม่ ----------
  bool _hasThai(String s) {
    for (final r in s.runes) {
      if (r >= 0x0E00 && r <= 0x0E7F) return true;
    }
    return false;
  }

  Future<List<Track>> _searchThaiNew(String query, {int limit = 30}) async {
    final items = await _itunesSearchRaw(
      query,
      limit: limit,
      country: 'TH',
      lang: 'th_th',
    );
    final now = DateTime.now();
    final filtered = items.where((m) {
      final name = (m['trackName'] ?? '') as String;
      final artist = (m['artistName'] ?? '') as String;
      final hasThai = _hasThai(name) || _hasThai(artist);

      final rdStr = m['releaseDate'] as String?;
      bool fresh = true;
      if (rdStr != null) {
        final rd = DateTime.tryParse(rdStr);
        if (rd != null) {
          fresh = rd.year >= 2024 &&
              rd.isBefore(now.add(const Duration(days: 1)));
        }
      }
      return hasThai && fresh;
    }).toList();

    return filtered.map((e) => Track.fromItunes(e)).toList();
  }

  /// 🔥 Trending (Thai only, ใหม่)
  Future<List<Track>> trending({required int limit}) async {
    final seeds = <String>[
      'เพลงใหม่ 2025 ไทย',
      'เพลงฮิต 2025 ไทย',
      'เพลงไทยมาแรง',
      'Thai pop 2025',
      'Thai indie 2025',
    ];
    final lists =
        await Future.wait(seeds.map((q) => _searchThaiNew(q, limit: 30)));
    final map = <String, Track>{};
    for (final l in lists) {
      for (final t in l) {
        map[t.trackId] = t;
      }
    }
    return map.values.take(limit).toList();
  }

  /// 🎵 Popular (Thai only, ใหม่) — แบบ “เพลง”
  Future<List<Track>> popular({required int limit}) async {
    final seeds = <String>[
      'Top Thai songs 2025',
      'Thai hits 2025',
      'เพลงไทยติดชาร์ต 2025',
      'เพลงไทยมาแรง 2025',
    ];
    final lists =
        await Future.wait(seeds.map((q) => _searchThaiNew(q, limit: 30)));
    final map = <String, Track>{};
    for (final l in lists) {
      for (final t in l) {
        map[t.trackId] = t;
      }
    }
    return map.values.take(limit).toList();
  }

  // ---------- Albums (สำหรับ Popular album) ----------
  Future<List<Map<String, dynamic>>> _itunesSearchAlbumsRaw(
    String query, {
    int limit = 25,
    String country = 'TH',
    String lang = 'th_th',
  }) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    final url = Uri.parse(
      '$_itunesBase/search'
      '?term=${Uri.encodeQueryComponent(q)}'
      '&media=music&entity=album'
      '&country=$country&lang=$lang'
      '&limit=$limit',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception('Album search failed (${res.statusCode})');
    }
    final data =
        json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final List results = (data['results'] as List?) ?? [];
    return results.map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  /// 🎧 Popular album (Thai only) — map เป็น Track เพื่อใช้คอมโพเนนต์กริดเดิม
  Future<List<Track>> popularAlbums({required int limit}) async {
    final seeds = <String>[
      'อัลบั้ม ไทย 2025',
      'Thai albums 2025',
      'อัลบั้มใหม่ ไทย',
      'Thai pop album 2025',
      'อัลบั้มมาแรง ไทย',
    ];

    final lists =
        await Future.wait(seeds.map((q) => _itunesSearchAlbumsRaw(q, limit: 30)));

    // รวม + de-dup ตาม collectionId
    final byId = <String, Map<String, dynamic>>{};
    for (final l in lists) {
      for (final m in l) {
        final id = (m['collectionId'] ?? m['collectionName'] ?? '').toString();
        if (id.isEmpty) continue;
        byId[id] = m;
      }
    }

    // แปลง album -> Track (ไม่มี preview)
    final items = byId.values.take(limit).map((m) {
      final art = (m['artworkUrl100'] ?? '') as String;
      return Track(
        trackId: (m['collectionId'] ?? m['collectionName'] ?? '').toString(),
        trackName: (m['collectionName'] ?? '') as String,
        artistName: (m['artistName'] ?? '') as String,
        artworkUrl: art.isEmpty ? '' : art.replaceAll('100x100', '400x400'),
        previewUrl: null,
        durationMs: null,
      );
    }).toList();

    return items;
  }

  /// ดึงเพลงทั้งหมดของอัลบั้มจาก collectionId (ใช้ใน AlbumPage)
  Future<List<Track>> fetchAlbumTracks(String collectionId) async {
    if (collectionId.isEmpty) return [];
    final url = Uri.parse(
      '$_itunesBase/lookup?id=$collectionId&entity=song&country=TH&lang=th_th',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception('Lookup album failed (${res.statusCode})');
    }
    final data = json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final List items = (data['results'] as List?) ?? [];
    final songs = items.where((e) {
      final m = (e as Map).cast<String, dynamic>();
      return m['wrapperType'] == 'track';
    }).toList();

    return songs.map((e) => Track.fromItunes(e as Map<String, dynamic>)).toList();
  }

  // ---------- Artists ----------
  Future<List<Artist>> searchArtists(String query, {int limit = 25}) async {
    final url = Uri.parse(
      '$_itunesBase/search'
      '?term=${Uri.encodeQueryComponent(query.trim())}'
      '&entity=musicArtist&country=TH&lang=th_th&limit=$limit',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Artist search failed');
    final data =
        json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final List items = (data['results'] as List?) ?? [];
    return items
        .map((j) => Artist(
              artistId:
                  ((j as Map<String, dynamic>)['artistId'] ?? '').toString(),
              artistName: j['artistName'] ?? '',
            ))
        .toList();
  }

  Future<List<Track>> fetchTopSongsByArtist(String artistId,
      {int limit = 20}) async {
    final url = Uri.parse(
      '$_itunesBase/lookup?id=$artistId&entity=song&country=TH&lang=th_th&limit=$limit',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Lookup artist failed');
    final data =
        json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final List items = (data['results'] as List?) ?? [];
    final songs =
        items.where((e) => (e as Map)['wrapperType'] == 'track').toList();
    return songs.map((e) => Track.fromItunes(e as Map<String, dynamic>)).toList();
  }

  Future<String?> fetchArtistArtwork(String artistId) async {
    final songs = await fetchTopSongsByArtist(artistId, limit: 1);
    if (songs.isEmpty) return null;
    return songs.first.artworkUrl;
  }

  /// ใช้กรณีมี trackId แต่ object ไม่มี previewUrl (เช่นโหลดมาจากแหล่งอื่น)
  Future<String?> lookupPreview(String trackId) async {
    if (trackId.isEmpty) return null;
    final url = Uri.parse('$_itunesBase/lookup?id=$trackId&entity=song&country=TH&lang=th_th');
    final res = await http.get(url);
    if (res.statusCode != 200) return null;
    final data = json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final List items = (data['results'] as List?) ?? [];
    final track = items.cast<Map>().firstWhere(
      // ignore: unnecessary_cast
      (e) => (e as Map)['wrapperType'] == 'track',
      orElse: () => {},
    );
    if (track.isEmpty) return null;
    return (track['previewUrl'] as String?) ?? '';
  }

  topSongsByArtist(String artistId, {required int limit}) {}
}
