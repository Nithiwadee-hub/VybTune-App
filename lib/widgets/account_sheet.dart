import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> showAccountSheet(BuildContext context) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    // ถ้ายังไม่ได้ล็อกอินก็ไม่ต้องแสดง
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('กรุณาเข้าสู่ระบบก่อน')),
    );
    return;
  }

  final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

  await showModalBottomSheet(
    context: context,
    isScrollControlled: false,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: docRef.snapshots(),
          builder: (context, snap) {
            final data = snap.data?.data() ?? {};
            final username = (data['username'] ?? '').toString().trim();
            final avatar = (data['avatarUrl'] ?? '').toString().trim();

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // แถบปิด (X)
                Row(
                  children: [
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),

                // ไอคอนโปรไฟล์กลม ๆ (ถ้าไม่มีรูป ใช้ไอคอน)
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFECECEC),
                  ),
                  alignment: Alignment.center,
                  clipBehavior: Clip.antiAlias,
                  child: avatar.isNotEmpty
                      ? Image.network(
                          avatar,
                          fit: BoxFit.cover,
                          width: 76,
                          height: 76,
                          errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 36),
                        )
                      : const Icon(Icons.person, size: 36),
                ),

                const SizedBox(height: 16),

                // กล่อง Username (อ่านอย่างเดียว)
                SizedBox(
                  height: 48,
                  child: TextField(
                    controller: TextEditingController(
                      text: username.isEmpty ? 'User' : username,
                    ),
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: 'Username',
                      filled: true,
                      fillColor: const Color(0xFFF3F1F5),
                      prefixIcon: const Icon(Icons.person_outline),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            );
          },
        ),
      );
    },
  );
}
