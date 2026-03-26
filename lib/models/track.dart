class Track {
  final String trackId;
  final String trackName;
  final String artistName;
  final String artworkUrl;
  final String? previewUrl;   
  final int? durationMs;

  const Track({
    required this.trackId,
    required this.trackName,
    required this.artistName,
    required this.artworkUrl,
    this.previewUrl,
    this.durationMs,
  });

  Track copyWith({
    String? trackId,
    String? trackName,
    String? artistName,
    String? artworkUrl,
    String? previewUrl,
    int? durationMs,
  }) {
    return Track(
      trackId: trackId ?? this.trackId,
      trackName: trackName ?? this.trackName,
      artistName: artistName ?? this.artistName,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      previewUrl: previewUrl ?? this.previewUrl,
      durationMs: durationMs ?? this.durationMs,
    );
  }

  /// แปลงจากผลลัพธ์ iTunes Search API
  factory Track.fromItunes(Map<String, dynamic> j) {
    return Track(
      trackId: (j['trackId'] ?? j['collectionId'] ?? j['artistId'] ?? '').toString(),
      trackName: j['trackName'] ?? j['collectionName'] ?? j['artistName'] ?? '',
      artistName: j['artistName'] ?? '',
      artworkUrl: (j['artworkUrl100'] ?? j['artworkUrl60'] ?? j['artworkUrl30'] ?? '') as String,
      previewUrl: j['previewUrl'] as String?,
      durationMs: (j['trackTimeMillis'] is num) ? (j['trackTimeMillis'] as num).toInt() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trackId': trackId,
      'trackName': trackName,
      'artistName': artistName,
      'artworkUrl': artworkUrl,
      'previewUrl': previewUrl,
      'durationMs': durationMs,
    };
  }
}
