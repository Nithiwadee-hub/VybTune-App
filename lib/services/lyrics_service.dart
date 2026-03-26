import 'dart:convert';
import 'package:http/http.dart' as http;

class LyricsService {
  /// ดึงเนื้อเพลงจาก LRCLIB (best-effort)
  Future<String?> fetchLyrics({
    required String artist,
    required String title,
  }) async {
    final url = Uri.parse(
      'https://lrclib.net/api/get?artist_name=${Uri.encodeQueryComponent(artist)}&track_name=${Uri.encodeQueryComponent(title)}',
    );
    final r = await http.get(url);
    if (r.statusCode != 200) return null;
    final j = json.decode(utf8.decode(r.bodyBytes));
    return (j['plainLyrics'] ?? j['syncedLyrics'])?.toString();
  }
}
