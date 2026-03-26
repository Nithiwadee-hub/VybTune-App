// lib/services/auth_service.dart
//
// AuthService เวอร์ชันเชื่อม Firebase จริง
// - ฟังสถานะ login/logout ผ่าน authStateChanges
// - Sign up: สร้างผู้ใช้ + บันทึกโปรไฟล์ลง Firestore ที่ /users/{uid}
// - Login/Logout: ใช้งาน FirebaseAuth ตรง ๆ
//
// ต้องแน่ใจว่าได้เรียก Firebase.initializeApp() ใน main() แล้ว
// และเพิ่ม dependency ใน pubspec.yaml:
//   firebase_auth: ^5.0.0
//   cloud_firestore: ^5.0.0
//
// Firestore Rules แนะนำ (ให้เจ้าของอ่าน/เขียนของตัวเองเท่านั้น):
// rules_version = '2';
// service cloud.firestore {
//   match /databases/{database}/documents {
//     match /users/{uid}/{document=**} {
//       allow read, write: if request.auth != null && request.auth.uid == uid;
//     }
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();
  static final AuthService _i = AuthService._();
  factory AuthService() => _i;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// stream สำหรับฟังการเปลี่ยนแปลงสถานะผู้ใช้ (null = ไม่ได้ล็อกอิน)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// ผู้ใช้ปัจจุบัน (อาจเป็น null)
  User? get currentUser => _auth.currentUser;

  bool get isLoggedIn => currentUser != null;

  /// ลงชื่อเข้าใช้ด้วยอีเมล/รหัสผ่าน
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return cred.user;
  }

  /// สมัครสมาชิก + บันทึกโปรไฟล์พื้นฐานลง Firestore
  Future<User?> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    // สร้างผู้ใช้ใน FirebaseAuth
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;

    if (user != null) {
      // อัปเดต displayName บน Auth (optional)
      await user.updateDisplayName(username.trim());

      // บันทึกโปรไฟล์ผู้ใช้ลง Firestore ที่ /users/{uid}
      final userRef = _db.collection('users').doc(user.uid);
      await userRef.set({
        'email': email.trim(),
        'username': username.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        // เผื่อไว้ต่อยอด: avatarUrl, bio, etc.
      }, SetOptions(merge: true));
    }
    return user;
  }

  /// ออกจากระบบ
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// (ออปชัน) ล็อกอินแบบ Anonymous ถ้าต้องการโหมดทดสอบ
  Future<User?> signInAnonymouslyIfNeeded() async {
    if (_auth.currentUser == null) {
      final cred = await _auth.signInAnonymously();
      // สร้าง doc ผู้ใช้เปล่า ๆ ไว้ด้วย (เผื่อ favorites จะถูกสร้าง)
      await _db.collection('users').doc(cred.user!.uid).set({
        'isAnonymous': true,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return cred.user;
    }
    return _auth.currentUser;
  }
}
