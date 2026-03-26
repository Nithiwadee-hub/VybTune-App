// lib/pages/favorites_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const headerBg = Color(0xFFE5E3E3);

    return Scaffold(
      body: Column(
        children: [
          // หัวแบบใน PDF
          Container(
            color: headerBg,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Favorites',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                TabBar(
                  controller: _tab,
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.black54,
                  indicatorColor: Colors.black87,
                  tabs: const [
                    Tab(text: 'Songs'),
                    Tab(text: 'Artists'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: const [
                _FavList(type: 'song'),
                _FavList(type: 'artist'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavList extends StatelessWidget {
  final String type; // 'song' | 'artist'
  const _FavList({required this.type});

  Stream<QuerySnapshot<Map<String, dynamic>>> _stream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      // ให้ Stream ว่าง เพื่อให้ UI แสดงข้อความ “ยังไม่ได้เข้าสู่ระบบ”
      return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .where('type', isEqualTo: type)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Center(child: Text('กรุณาเข้าสู่ระบบก่อนใช้งาน Favorites'));
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('เกิดข้อผิดพลาด: ${snap.error}'));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Text(
              type == 'song' ? 'ยังไม่มีเพลงที่ถูกใจ' : 'ยังไม่มีศิลปินที่ถูกใจ',
              style: const TextStyle(color: Colors.black54),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final d = docs[i];
            final m = d.data();

            final artwork = (m['artwork'] ?? m['artworkUrl'] ?? '') as String;
            final title = (m['title'] ?? m['trackName'] ?? '') as String;
            final subtitle = (m['subtitle'] ?? m['artistName'] ?? '') as String;

            return ListTile(
              leading: ClipRRect(
                borderRadius:
                    BorderRadius.circular(type == 'artist' ? 28 : 8),
                child: artwork.isEmpty
                    ? Container(
                        width: 56,
                        height: 56,
                        color: const Color(0xFFECECEC),
                        child: Icon(
                          type == 'artist' ? Icons.person : Icons.music_note,
                          color: Colors.black54,
                        ),
                      )
                    : Image.network(
                        artwork,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 56,
                          height: 56,
                          color: const Color(0xFFECECEC),
                          child: Icon(
                            type == 'artist'
                                ? Icons.person
                                : Icons.music_note,
                            color: Colors.black54,
                          ),
                        ),
                      ),
              ),
              title: Text(title,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(subtitle,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                tooltip: 'นำออกจากถูกใจ',
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () async {
                  try {
                    await d.reference.delete();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('นำออกจากรายการถูกใจแล้ว'),
                        duration: const Duration(milliseconds: 900),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('ลบไม่สำเร็จ: $e')),
                    );
                  }
                },
              ),
            );
          },
        );
      },
    );
  }
}
