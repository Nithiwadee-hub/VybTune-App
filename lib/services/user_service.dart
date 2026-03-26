import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// เก็บ/ดึงข้อมูลผู้ใช้จาก Firestore
/// โครงสร้าง: users/{uid} => { username, email, avatarUrl, createdAt, updatedAt }
class UserService {
  UserService._();
  static final UserService instance = UserService._();

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// doc ของผู้ใช้ปัจจุบัน
  DocumentReference<Map<String, dynamic>> get _doc {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No current user');
    }
    return _db.collection('users').doc(uid);
  }

  /// สร้างเอกสารเริ่มต้นถ้ายังไม่มี แล้วคืนค่าข้อมูลล่าสุด
  Future<Map<String, dynamic>> ensureUserDoc() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No current user');

    final snap = await _doc.get();
    if (!snap.exists) {
      final usernameFromAuth =
          (user.displayName ?? '').trim().isNotEmpty ? user.displayName : null;

      await _doc.set({
        'username': usernameFromAuth ?? 'User',
        'email': user.email ?? '',
        'avatarUrl': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final created = await _doc.get();
      return created.data() ?? {};
    }
    return snap.data() ?? {};
  }

  /// สตรีมข้อมูลผู้ใช้ (อัปเดตเรียลไทม์)
  Stream<Map<String, dynamic>?> streamUser() {
    return _doc.snapshots().map((s) => s.data());
  }

  /// อัปเดต username
  Future<void> updateUsername(String name) async {
    await _doc.update({
      'username': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // อัปเดต displayName ใน Auth ด้วย (บางหน้าอาจอ้างอิงได้)
    try {
      await _auth.currentUser?.updateDisplayName(name.trim());
    } catch (_) {}
  }

  /// อัปเดต URL รูปโปรไฟล์ (รองรับภายหลังถ้าคุณจะเพิ่มอัปโหลดรูป)
  Future<void> updateAvatarUrl(String url) async {
    await _doc.update({
      'avatarUrl': url,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
