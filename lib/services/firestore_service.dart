import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'anon';

  /// ดึงคอร์ดจาก Firestore
  Future<String?> getChords(String trackId) async {
    final snap = await _db
        .collection('users')
        .doc(_uid)
        .collection('chords')
        .doc(trackId)
        .get();
    return snap.data()?['chords'] as String?;
  }

  /// บันทึกคอร์ดไป Firestore
  Future<void> saveChords(String trackId, String text) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('chords')
        .doc(trackId)
        .set({
      'chords': text,
      'ts': FieldValue.serverTimestamp(),
    });
  }
}
