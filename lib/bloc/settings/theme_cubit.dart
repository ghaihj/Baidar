import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const String _key = 'theme_mode';

  ThemeCubit() : super(ThemeMode.light) {
    _load();
  }

  // تحميل المحفوظ
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key) ?? 'light';
    emit(saved == 'dark' ? ThemeMode.dark : ThemeMode.light);
  }

  // تغيير الوضع + حفظ
  Future<void> setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode == ThemeMode.dark ? 'dark' : 'light');
    emit(mode);
  }

  // toggle (تبديل سريع)
  Future<void> toggle() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await setTheme(newMode);
  }

  // هل هو داكن؟
  bool get isDark => state == ThemeMode.dark;
}
