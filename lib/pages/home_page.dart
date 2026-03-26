import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/theme_service.dart';

import 'home_tab.dart';
import 'search_page.dart';
import 'account_page.dart';
import 'find_page.dart';
import 'favorites_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int idx = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeTab(onMenu: () => _scaffoldKey.currentState?.openDrawer()),
      const SearchPage(key: ValueKey('search')),
      const AccountPage(),
      const FindPage(),
      const FavoritesPage(),
    ];

    // Fallback สี ถ้า navigationBarTheme ไม่ได้กำหนด
    final navTheme = Theme.of(context).navigationBarTheme;
    final navBg = navTheme.backgroundColor ?? const Color(0xFFEDE9EF);
    final navIndicator = navTheme.indicatorColor ?? const Color(0xFFD9CFF3);

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context),
      body: IndexedStack(index: idx, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        backgroundColor: navBg,
        indicatorColor: navIndicator,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_none_rounded),
            selectedIcon: Icon(Icons.mic_rounded),
            label: 'Find',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    final theme = context.watch<ThemeService>();
    final isDark = theme.isDark;

    return Drawer(
      child: SafeArea(
        child: Container(
          color: isDark
              ? const Color(0xFF423A3A)
              : Theme.of(context).scaffoldBackgroundColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'VybTune',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(Icons.keyboard_double_arrow_left_rounded,
                          color: isDark ? Colors.white : Colors.black87),
                      onPressed: () => Navigator.pop(context), // ⬅ ปิด Drawer โดยตรง
                    ),
                  ],
                ),
              ),
              Divider(
                color:
                    (isDark ? Colors.white : Colors.black).withOpacity(0.2),
                height: 1,
              ),

              // Mode switch
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                secondary: Icon(Icons.dark_mode_outlined,
                    color: isDark ? Colors.white : Colors.black87),
                title: Text('mode',
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87)),
                value: isDark,
                onChanged: (_) => theme.toggle(),
              ),

              // (ถ้ามีหน้า Developer)
              ListTile(
                leading: Icon(Icons.person_outline,
                    color: isDark ? Colors.white : Colors.black87),
                title: Text('Developer',
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/developer');
                },
              ),

              // Logout
              ListTile(
                leading: Icon(Icons.logout,
                    color: isDark ? Colors.white : Colors.black87),
                title: Text('log out',
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87)),
                onTap: () async {
                  try {
                    await FirebaseAuth.instance.signOut();
                  } catch (_) {}
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                        context, '/login', (_) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
