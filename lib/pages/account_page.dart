import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/user_service.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  @override
  void initState() {
    super.initState();
    // สร้าง doc เริ่มต้นให้ถ้ายังไม่มี
    UserService.instance.ensureUserDoc();
  }

  @override
  Widget build(BuildContext context) {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) {
      return const Scaffold(
        body: Center(child: Text('กรุณาเข้าสู่ระบบก่อน')),
      );
    }

    const headerBg = Color(0xFFE5E3E3);

    return Scaffold(
      body: Column(
        children: [
          // หัวเทาโค้ง ให้โทนเหมือน PDF
          Container(
            decoration: const BoxDecoration(
              color: headerBg,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Text(
                  'Account',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'แก้ไข username',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showEditUsername(context),
                ),
              ],
            ),
          ),

          // ข้อมูลผู้ใช้: รูป + username (เท่านั้น)
          Expanded(
            child: Center(
              child: StreamBuilder<Map<String, dynamic>?>(
                stream: UserService.instance.streamUser(),
                builder: (context, snap) {
                  final m = snap.data ?? {};
                  final name = (m['username'] ?? '').toString().trim();
                  final avatarUrl = (m['avatarUrl'] ?? '').toString().trim();

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Avatar(url: avatarUrl, size: 86),
                      const SizedBox(height: 12),
                      Text(
                        name.isEmpty ? 'User' : name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        u.email ?? '',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () => _showEditUsername(context),
                        icon: const Icon(Icons.edit),
                        label: const Text('แก้ไข Username'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditUsername(BuildContext context) async {
    final cur = await UserService.instance.ensureUserDoc();
    final c = TextEditingController(text: (cur['username'] ?? '').toString());
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('แก้ไข Username'),
        content: TextField(
          controller: c,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            hintText: 'Username',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ยกเลิก')),
          FilledButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('บันทึก')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await UserService.instance.updateUsername(name);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('อัปเดต username แล้ว')),
      );
    }
  }
}

class _Avatar extends StatelessWidget {
  final String? url;
  final double size;
  const _Avatar({this.url, this.size = 80});

  @override
  Widget build(BuildContext context) {
    final has = (url ?? '').isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size),
      child: Container(
        width: size,
        height: size,
        color: const Color(0xFFECECEC),
        child: has
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, size: 42, color: Colors.black45),
              )
            : const Icon(Icons.person, size: 42, color: Colors.black45),
      ),
    );
  }
}
