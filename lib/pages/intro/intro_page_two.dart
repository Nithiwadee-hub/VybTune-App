import 'package:flutter/material.dart';
import '../onboarding_page.dart';

class IntroPageTwo extends StatelessWidget {
  const IntroPageTwo({super.key});
  static const routeName = '/intro2';

  void _goOnboarding(BuildContext context) {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => const OnboardingPage(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // ปัดซ้าย หรือแตะที่หน้าจอ → ไปหน้าปุ่ม Log in (OnboardingPage)
      onTap: () => _goOnboarding(context),
      onHorizontalDragEnd: (d) {
        if (d.primaryVelocity != null && d.primaryVelocity! < 0) {
          _goOnboarding(context);
        }
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/slide2.jpg', fit: BoxFit.cover),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(),
                    const Text(
                      'เพลย์ลิสต์ที่ใช่',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'จัดเพลย์ลิสต์ให้ตรงใจ\nพร้อมเริ่มต้น',
                      style: TextStyle(
                        color: Colors.white,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        fontSize: 26,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: _CtaPill(onPressed: () => _goOnboarding(context)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CtaPill extends StatelessWidget {
  final VoidCallback onPressed;
  const _CtaPill({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 38,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: Colors.black87,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text(
          'เริ่มต้น',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
