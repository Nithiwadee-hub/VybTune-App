import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// โครงสร้างข้อมูลที่ใช้:
/// users/{uid}/favorites/{favDocId}
///   - id: String        (รหัสเพลง/ศิลปิน)
///   - type: String      ('song' | 'artist' | 'album' ...)
///   - title: String
///   - subtitle: String
///   - artwork: String
///   - createdAt: Timestamp
class FavoritesService {
  FavoritesService._();
  static final FavoritesService instance = FavoritesService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  /// สร้าง path ไปที่ subcollection favorites ของผู้ใช้ปัจจุบัน
  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  /// คืนค่า docId ที่ไม่ชนกันระหว่างชนิดต่าง ๆ
  String _docKey(String id, String type) => '${type}_$id';

  /// toggle add/remove favorite
  Future<void> toggle({
    required String id,
    required String title,
    required String subtitle,
    required String artwork,
    required String type, // 'song' | 'artist'
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Not signed in');
    }

    final key = _docKey(id, type);
    final ref = _col(user.uid).doc(key);
    final snap = await ref.get();

    if (snap.exists) {
      await ref.delete();
    } else {
      await ref.set({
        'id': id,
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'artwork': artwork,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  /// stream รายการ favorite ตามชนิดที่ต้องการ
  Stream<List<Map<String, dynamic>>> favoritesStream({required String type}) {
    final user = _auth.currentUser;
    if (user == null) {
      // ยังไม่ล็อกอิน -> คืนลิสต์ว่างแบบ stream
      return Stream.value(const <Map<String, dynamic>>[]);
    }

    return _col(user.uid)
        .where('type', isEqualTo: type)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((qs) => qs.docs.map((d) => d.data()).toList());
  }

  /// stream สถานะเป็น favorite ของ id + type
  Stream<bool> isFavorite({required String id, required String type}) {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(false);

    final key = _docKey(id, type);
    return _col(user.uid).doc(key).snapshots().map((s) => s.exists);
  }

  /// ดึงครั้งเดียวว่าเป็น favorite ไหม (ถ้าจำเป็น)
  Future<bool> isFavoriteOnce({required String id, required String type}) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final key = _docKey(id, type);
    final snap = await _col(user.uid).doc(key).get();
    return snap.exists;
  }
}
