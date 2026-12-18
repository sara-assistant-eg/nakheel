import 'package:flutter/material.dart';

/// ألوان وخطوط الشاشات المرسومة في مجلد design/.
class AppColors {
  static const g900 = Color(0xFF0B2B20);
  static const g800 = Color(0xFF0F3A2B);
  static const g700 = Color(0xFF14503B);
  static const g600 = Color(0xFF1B6A4C);
  static const g500 = Color(0xFF22845E);
  static const g100 = Color(0xFFDCEBE2);
  static const sand = Color(0xFFFBF7EF);
  static const sand2 = Color(0xFFF2E9D8);
  static const amber = Color(0xFFD08A1E);
  static const amberLight = Color(0xFFFBE9C9);
  static const red = Color(0xFFB4432F);
  static const redLight = Color(0xFFFBE2DC);
  static const ink = Color(0xFF12211B);
  static const muted = Color(0xFF6C7C74);
  static const line = Color(0xFFE8E1D3);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.sand,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.g800,
        secondary: AppColors.amber,
        surface: Colors.white,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'Cairo',
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.g800,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
    );
  }
}
