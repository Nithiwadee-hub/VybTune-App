import 'package:flutter/material.dart';
import '../services/favorites_service.dart';

class FavoriteButton extends StatelessWidget {
  final String trackId;
  final String trackName;
  final String artistName;
  final String artworkUrl;
  final String type; // 'song' หรือ 'artist'

  const FavoriteButton({
    super.key,
    required this.trackId,
    required this.trackName,
    required this.artistName,
    required this.artworkUrl,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: FavoritesService.instance.isFavorite(id: trackId, type: type),
      builder: (context, snap) {
        final isFav = snap.data ?? false;
        return IconButton(
          tooltip: isFav ? 'ลบออกจาก Favorite' : 'เพิ่มใน Favorite',
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.red : Colors.grey[700],
          ),
          onPressed: () async {
            try {
              await FavoritesService.instance.toggle(
                id: trackId,
                title: trackName,
                subtitle: artistName,
                artwork: artworkUrl,
                type: type,
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('ผิดพลาด: $e')),
              );
            }
          },
        );
      },
    );
  }
}
