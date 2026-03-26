import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _user = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide1 = true, _hide2 = true;
  bool _loading = false;

  @override
  void dispose() {
    _user.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  InputDecoration _pill(String label, {Widget? suffix, IconData? icon}) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      prefixIcon: Icon(icon ?? Icons.person_outline),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black26),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black54, width: 1.2),
      ),
    );
  }

  Future<void> _signup() async {
    final username = _user.text.trim();
    final email = _email.text.trim().toLowerCase(); // 👈 normalize
    final pass = _pass.text;
    final confirm = _confirm.text;

    String? error;
    if (username.isEmpty) error = 'กรอก Username ก่อน';
    else if (email.isEmpty) error = 'กรอก Email ก่อน';
    else if (!email.contains('@')) error = 'Email ไม่ถูกต้อง';
    else if (pass.length < 6) error = 'รหัสผ่านอย่างน้อย 6 ตัวอักษร';
    else if (pass != confirm) error = 'รหัสผ่านไม่ตรงกัน';

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    setState(() => _loading = true);
    UserCredential? cred;
    try {
      // สมัครผู้ใช้
      cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: pass);

      // อัปเดต displayName
      await cred.user?.updateDisplayName(username);

      // สร้าง/อัปเดตเอกสารใน Firestore ให้ตรงกับ account_sheet.dart
      final uid = cred.user!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'username': username,
        'email': email,
        'avatarUrl': '',              // 👈 เพิ่มฟิลด์นี้ไว้ก่อน
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } on FirebaseAuthException catch (e) {
      String msg = 'สมัครไม่สำเร็จ';
      if (e.code == 'email-already-in-use') msg = 'อีเมลนี้ถูกใช้แล้ว';
      else if (e.code == 'invalid-email') msg = 'อีเมลไม่ถูกต้อง';
      else if (e.code == 'weak-password') msg = 'รหัสผ่านสั้นเกินไป';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      // ถ้าเขียน Firestore ล้มเหลว ให้ roll back user ที่พึ่งสร้าง (กันข้อมูลค้าง)
      try { await cred?.user?.delete(); } catch (_) {}
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const sheetColor = Color(0xFFE8DDDB);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/Home.jpg', fit: BoxFit.cover),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: const BoxDecoration(
                color: sheetColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        width: 90,
                        height: 6,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const Text('Sign up',
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                      const SizedBox(height: 16),

                      TextField(
                        controller: _user,
                        textInputAction: TextInputAction.next,
                        decoration: _pill('Username', icon: Icons.person_outline),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: _pill('Email', icon: Icons.email_outlined),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pass,
                        obscureText: _hide1,
                        textInputAction: TextInputAction.next,
                        decoration: _pill(
                          'Password',
                          icon: Icons.lock_outline,
                          suffix: IconButton(
                            icon: Icon(_hide1 ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _hide1 = !_hide1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _confirm,
                        obscureText: _hide2,
                        decoration: _pill(
                          'Confirm Password',
                          icon: Icons.lock_outline,
                          suffix: IconButton(
                            icon: Icon(_hide2 ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _hide2 = !_hide2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        height: 36,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _signup,
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.black87,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 18, height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Sign up', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _loading ? null : () => Navigator.pushReplacementNamed(context, '/login'),
                        child: const Text('มีบัญชีอยู่แล้ว? Log in'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
