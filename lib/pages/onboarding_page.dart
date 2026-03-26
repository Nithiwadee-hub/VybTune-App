import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatefulWidget {
  /// ถ้าส่ง onFinish มา จะถูกเรียกตอนไปหน้า Login
  final Future<void> Function()? onFinish;
  const OnboardingPage({super.key, this.onFinish});

  static const routeName = '/onboarding';

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const double _sheetHeight = 96;
  static const double _swipeThreshold = 28; // ต้องปัดขึ้นเกินค่านี้ถึงจะไป Login
  double _dragDy = 0; // เก็บระยะปัด

  Future<void> _goLogin() async {
    if (widget.onFinish != null) {
      await widget.onFinish!.call();
      return;
    }
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('seen_onboarding', true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1) สไลด์พื้นหลังอัตโนมัติ
          const Positioned.fill(
            child: _SlidesBackground(
              images: [
                'assets/images/slide1.jpg',
                'assets/images/slide2.jpg',
              ],
            ),
          ),

          // 2) ภาพ Home + gradient + ข้อความ
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/images/Home.jpg', fit: BoxFit.cover),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black54],
                    ),
                  ),
                ),
                const Positioned(
                  left: 24,
                  right: 24,
                  bottom: _sheetHeight + 60,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Music that move\nwith you',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                          height: 1.15,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Create playlists, find new tracks and\nlisten to your favorite music!',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3) แคปซูลล่าง: แตะ/ปัดขึ้นเพื่อไป Login
          Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _goLogin,
              onVerticalDragUpdate: (details) {
                // ถ้าปัดขึ้น details.delta.dy จะเป็นลบ
                _dragDy += details.delta.dy;
              },
              onVerticalDragEnd: (_) {
                if (_dragDy <= -_swipeThreshold) {
                  _goLogin();
                }
                _dragDy = 0;
              },
              child: Container(
                height: _sheetHeight,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8DDDB),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // แถบเล็ก ๆ ตรงกลาง (บอกนัยว่าปัดได้)
                        Container(
                          width: 90,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: 120,
                          height: 36,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: Colors.black87,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _goLogin,
                            child: const Text(
                              'Log in',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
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

/// สไลด์ภาพพื้นหลังแบบ auto (ปิดปัดด้วยมือ)
class _SlidesBackground extends StatefulWidget {
  final List<String> images;
  const _SlidesBackground({required this.images});

  @override
  State<_SlidesBackground> createState() => _SlidesBackgroundState();
}

class _SlidesBackgroundState extends State<_SlidesBackground> {
  late final PageController _pc;
  int _idx = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pc = PageController();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      _idx = (_idx + 1) % widget.images.length;
      if (mounted) {
        _pc.animateToPage(
          _idx,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      physics: const NeverScrollableScrollPhysics(),
      controller: _pc,
      itemCount: widget.images.length,
      itemBuilder: (_, i) => Image.asset(widget.images[i], fit: BoxFit.cover),
    );
  }
}
