import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  static const _key = 'theme_dark';
  bool _isDark = false;
  bool get isDark => _isDark;

  /// โหลดสถานะธีมจาก SharedPreferences
  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    _isDark = sp.getBool(_key) ?? false;
    notifyListeners();
  }

  /// สลับธีมและบันทึกค่า
  Future<void> toggle() async {
    _isDark = !_isDark;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_key, _isDark);
  }
}
