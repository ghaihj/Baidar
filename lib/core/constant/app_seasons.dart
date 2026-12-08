import 'package:flutter/material.dart';

class AppSeasons {
  // ✅ القيم العربية (مطابقة للـ DB)
  static const String spring = 'ربيع';
  static const String summer = 'صيف';
  static const String autumn = 'خريف';
  static const String winter = 'شتاء';

  static const List<String> all = [spring, summer, autumn, winter];

  static String getLocalizedName(String value, Locale locale) {
    final isArabic = locale.languageCode == 'ar';
    // ✅ القيم عربية أصلاً - نرجعها مباشرة للعربي
    // وللإنجليزي نترجمها
    if (isArabic) return value;  // ← القيمة نفسها عربية
    return _englishNames[value] ?? value;
  }

  static const Map<String, String> _englishNames = {
    spring: 'Spring',
    summer: 'Summer',
    autumn: 'Autumn',
    winter: 'Winter',
  };
}