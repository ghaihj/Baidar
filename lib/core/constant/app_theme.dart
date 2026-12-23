import 'package:baider_app/core/constant/app_colors.dart';
import 'package:flutter/material.dart';

class AppTheme {
  // ===================== الوضع الفاتح =====================
  static ThemeData get light {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.primarycolor,
      scaffoldBackgroundColor: const Color(0xFFF7F9F5),
      cardColor: Colors.white,
      dividerColor: Colors.grey[200]!,
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF7F9F5),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: AppColors.primarycolor,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: AppColors.primarycolor),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.black87),
        bodyMedium: TextStyle(color: Colors.black87),
        bodySmall: TextStyle(color: Colors.grey),
        titleLarge: TextStyle(
          color: AppColors.primarycolor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primarycolor,
        unselectedItemColor: Colors.grey[400],
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        elevation: 8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primarycolor, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primarycolor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primarycolor;
          }
          return Colors.grey[300];
        }),
      ),
      useMaterial3: true,
    );
  }
 
  // ===================== الوضع الداكن =====================
  static ThemeData get dark {
    const Color scaffoldDark = Color(0xFF0D1512); // خلفية الشاشة
    const Color cardDark = Color(0xFF16211B); // خلفية البطاقات
    const Color inputDark = Color(0xFF152615); // خلفية الـ Inputs
    const Color borderDark = Color(0xFF2E4636); // الحدود
    const Color textPrimary = Color(0xFFE8F5E9); // النصوص الرئيسية
    const Color textSecondary = Color(0xFF9ECCA4); // النصوص الثانوية
    const Color iconInactive = Color(0xFF7A8A80); // الأيقونات غير النشطة

    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.primarycolor,
      scaffoldBackgroundColor: scaffoldDark,
      cardColor: cardDark,
      dividerColor: borderDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: scaffoldDark, // ← ✅ نفس خلفية الشاشة (مو transparent)
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Color(0xFF74C67A), //<---------------- عدل 
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: AppColors.primarycolor),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        bodySmall: TextStyle(color: iconInactive),
        titleLarge: TextStyle(
          color: Color(0xFF74C67A), // <--------- هون بدنا نعدل 
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: scaffoldDark,
        selectedItemColor: AppColors.primarycolor,
        unselectedItemColor: iconInactive,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true, 
        showUnselectedLabels: true,
        elevation: 8,
      ),
      inputDecorationTheme: InputDecorationTheme( 
        filled: true,
        fillColor: inputDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primarycolor, width: 1.5),
        ),
        hintStyle: const TextStyle(color: iconInactive),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primarycolor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return Colors.white70;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primarycolor;
          }
          return Colors.white24;
        }),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: inputDark,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderDark),
          ),
        ),
      ),
      useMaterial3: true,
    );
  }

  // ===================== ألوان مساعدة =====================
  static Color cardColor(BuildContext context) {
    return Theme.of(context).cardColor;
  }

  static Color background(BuildContext context) {
    return Theme.of(context).scaffoldBackgroundColor;
  }

  static Color textColor(BuildContext context) {
    return Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
  }

  static Color secondaryTextColor(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;
  }
}
