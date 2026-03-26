import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'services/theme_service.dart';
import 'services/auth_service.dart';

import 'pages/onboarding_page.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/signup_page.dart';
import 'pages/developer_page.dart';
import 'pages/search_page.dart';
import 'pages/find_page.dart';
import 'pages/account_page.dart';
import 'pages/favorites_page.dart';
import 'pages/intro/intro_page_one.dart';
import 'pages/intro/intro_page_two.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // anonymous sign-in เฉพาะกรณีที่ยังไม่มีผู้ใช้ (กันบางหน้าที่ต้องมี currentUser)
  try {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (_) {}

  // Theme
  final theme = ThemeService();
  await theme.load();

  runApp(MyApp(theme));
}

class MyApp extends StatelessWidget {
  final ThemeService theme;
  const MyApp(this.theme, {super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => theme),
        Provider(create: (_) => AuthService()),
      ],
      child: Consumer<ThemeService>(
        builder: (_, t, __) {
          const lightBg = Color(0xFFF6EFF6);
          const darkBg = Color(0xFF000000);
          final isDark = t.isDark;

          final base = ThemeData(
            useMaterial3: true,
            brightness: isDark ? Brightness.dark : Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6B5B95),
              brightness: isDark ? Brightness.dark : Brightness.light,
              surface: isDark ? darkBg : lightBg,
              background: isDark ? darkBg : lightBg,
            ),
            scaffoldBackgroundColor: isDark ? darkBg : lightBg,
            appBarTheme: AppBarTheme(
              backgroundColor: isDark ? darkBg : lightBg,
              elevation: 0,
              foregroundColor: isDark ? Colors.white : Colors.black,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor:
                  isDark ? const Color(0xFF4B4242) : const Color(0xFFEDE9EF),
              indicatorColor:
                  isDark ? const Color(0xFF6B5B95) : const Color(0xFFD9CFF3),
              labelTextStyle:
                  const WidgetStatePropertyAll(TextStyle(fontSize: 12)),
            ),
            textTheme: GoogleFonts.kanitTextTheme(),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6B5B95),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: base,
            routes: {
              '/intro1': (_) => const IntroPageOne(),
              '/intro2': (_) => const IntroPageTwo(),
              '/onboarding': (_) => const OnboardingPage(),
              '/login': (_) => const LoginPage(),
              '/signup': (_) => const SignupPage(),
              '/developer': (_) => const DeveloperPage(),
              '/home': (_) => const HomePage(),
              '/search': (_) => const SearchPage(),
              '/find': (_) => const FindPage(),
              '/account': (_) => const AccountPage(),
              '/favorites': (_) => const FavoritesPage(),
            },
            home: const OnboardingGate(),
          );
        },
      ),
    );
  }
}

/// เปิดแอพครั้งแรกให้แสดง Intro -> Onboarding ตามลำดับ
/// กันอาการหมุนค้าง: ถ้า `_seen` ยังไม่ทราบค่า ให้ fallback ไปหน้า IntroPageOne ทันที
class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key});
  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  bool? _seen;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final val = sp.getBool('seen_onboarding');
      // debug print ถ้าต้องการ
      // print('seen_onboarding = $val');
      if (!mounted) return;
      setState(() => _seen = val ?? false);
    } catch (_) {
      // ถ้ามีปัญหาให้ถือว่า "ยังไม่เคยเห็น" จะได้เข้าฟลโว์ intro/onboarding
      if (mounted) setState(() => _seen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fallback กันค้าง: ถ้ายังไม่ได้ค่า ให้ขึ้น Intro หน้าแรกเลย
    if (_seen == null) {
      return const IntroPageOne();
    }

    // ยังไม่เคยเห็น onboarding -> แสดงหน้า onboarding
    if (_seen == false) {
      return OnboardingPage(
        onFinish: () async {
          final sp = await SharedPreferences.getInstance();
          await sp.setBool('seen_onboarding', true);
          if (!mounted) return;
          Navigator.pushReplacementNamed(context, '/login');
        },
      );
    }

    // เคยเห็นแล้ว -> เข้า Home
    return const HomePage();
  }
}
