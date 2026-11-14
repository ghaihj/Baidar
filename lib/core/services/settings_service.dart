import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _notificationsKey = 'notifications_enabled';
  static const String _soundsKey = 'sounds_enabled';

  /// جلب حالة الإشعارات
  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? true;  // default: true
  }

  /// حفظ حالة الإشعارات
  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }

  /// جلب حالة أصوات الإشعارات
  Future<bool> getSoundsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundsKey) ?? true;  // default: true
  }

  /// حفظ حالة أصوات الإشعارات
  Future<void> setSoundsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundsKey, enabled);
  }
}   