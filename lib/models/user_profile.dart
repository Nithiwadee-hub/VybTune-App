import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String id;
  final String name;
  final String? avatarUrl;
  final Timestamp createdAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.createdAt,
    this.avatarUrl,
  });

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return UserProfile(
      id: d.id,
      name: (m['name'] ?? '').toString(),
      avatarUrl: (m['avatarUrl'] ?? '') == '' ? null : (m['avatarUrl'] as String),
      createdAt: (m['createdAt'] as Timestamp?) ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'avatarUrl': avatarUrl ?? '',
        'createdAt': createdAt,
      };
}
