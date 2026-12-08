import 'package:flutter/material.dart';

class AppRegions {
  // ✅ كله صغير (مطابق لـ DB enum بجدول users)
  static const String central = 'central';
  static const String northern = 'northern';
  static const String coastal = 'coastal'; 
  static const String southern = 'southern';
  static const String eastern = 'eastern';

  static const List<String> all = [
    central, northern, coastal, southern, eastern,
  ];

  static String getLocalizedName(String value, Locale locale) {
    final isArabic = locale.languageCode == 'ar';
    final map = isArabic ? _arabicNames : _englishNames;
    return map[value] ?? value;
  }

  // ✅ تحويل صغير → كبير (للـ API فقط)
  static String toFilterValue(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  static const Map<String, String> _englishNames = {
    central: 'Central', northern: 'Northern', coastal: 'Coastal',
    southern: 'Southern', eastern: 'Eastern',
  };

  static const Map<String, String> _arabicNames = {
    central: 'الوسطى', northern: 'الشمالية', coastal: 'الساحلية',
    southern: 'الجنوبية', eastern: 'الشرقية',
  };
}