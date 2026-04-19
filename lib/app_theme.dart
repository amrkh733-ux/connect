import 'package:flutter/material.dart';

class AppTheme {
  // 1. تعريف الألوان الأساسية كـ Constants
  static const Color primaryColor = Color(0xFF075E54); // أخضر واتساب الغامق
  static const Color accentColor = Color(0xFF25D366); // أخضر فاتح (للأزرار)
  static const Color backgroundColor = Color(
    0xFFF0F2F5,
  ); // خلفية التطبيق الهادئة

  // 2. بناء الثيم العام للتطبيق
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
        surface: Colors.white,
      ),

      // تنسيق شريط التطبيق العلوي (AppBar)
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white, // لون النص والأيقونات
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      // تنسيق الزر العائم (Floating Action Button)
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),

      // تنسيق النصوص (يمكنك إضافة المزيد هنا لاحقاً)
      textTheme: const TextTheme(
        titleMedium: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        bodyMedium: TextStyle(color: Colors.black87, fontSize: 14),
      ),
    );
  }
}
