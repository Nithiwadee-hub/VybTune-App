import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class ProfilesService {
  ProfilesService._();
  static final ProfilesService instance = ProfilesService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  String get _uid {
    final u = _auth.currentUser;
    if (u == null) {
      throw StateError('Not signed in');
    }
    return u.uid;
  }

  // PATHS
  CollectionReference<Map<String, dynamic>> get _profilesCol =>
      _db.collection('users').doc(_uid).collection('profiles');

  DocumentReference<Map<String, dynamic>> get _metaDoc =>
      _db.collection('users').doc(_uid).collection('meta').doc('state');

  /// รายชื่อโปรไฟล์ของผู้ใช้
  Stream<List<UserProfile>> profilesStream() {
    return _profilesCol.orderBy('createdAt').snapshots().map(
          (qs) => qs.docs.map((d) => UserProfile.fromDoc(d)).toList(),
        );
  }

  /// id ของโปรไฟล์ที่ใช้งานอยู่
  Stream<String?> currentProfileIdStream() {
    return _metaDoc.snapshots().map((d) => (d.data() ?? {})['currentProfileId'] as String?);
  }

  /// เซ็ตโปรไฟล์ปัจจุบัน
  Future<void> setCurrentProfile(String profileId) async {
    await _metaDoc.set({'currentProfileId': profileId}, SetOptions(merge: true));
  }

  /// สร้างโปรไฟล์ใหม่ (และตั้งเป็น current ถ้ายังไม่มี)
  Future<void> createProfile({required String name, String? avatarUrl}) async {
    final now = Timestamp.now();
    final ref = _profilesCol.doc();
    await ref.set({
      'name': name,
      'avatarUrl': avatarUrl ?? '',
      'createdAt': now,
    });

    // ถ้ายังไม่มี current ให้ตั้งอันแรก
    final metaSnap = await _metaDoc.get();
    if (!metaSnap.exists || (metaSnap.data()?['currentProfileId'] ?? '') == '') {
      await setCurrentProfile(ref.id);
    }
  }

  /// ลบโปรไฟล์ (ถ้าลบตัวที่ใช้งานอยู่ จะลบเฉยๆ current อาจกลายเป็น null)
  Future<void> deleteProfile(String profileId) async {
    await _profilesCol.doc(profileId).delete();
    final meta = await _metaDoc.get();
    if ((meta.data()?['currentProfileId'] ?? '') == profileId) {
      await _metaDoc.set({'currentProfileId': null}, SetOptions(merge: true));
    }
  }
}
