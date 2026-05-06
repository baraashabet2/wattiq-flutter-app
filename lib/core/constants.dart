import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF191918);
  static const backgroundSoft = Color(0xFF20201F);
  static const card = Color(0xFF2B2B29);
  static const cardElevated = Color(0xFF323230);
  static const surface = Color(0xFF242423);
  static const surfaceAlt = Color(0xFF1F1F1E);
  static const border = Color(0xFF474743);
  static const borderLight = Color(0xFF5A5A55);

  static const primary = Color(0xFFEF4B4D);
  static const primaryDark = Color(0xFFD93F42);
  static const primaryLight = Color(0xFFFFE9E9);

  static const green = Color(0xFF21B487);
  static const greenLight = Color(0xFFDDF7EE);
  static const blue = Color(0xFF3E7FC4);
  static const blueLight = Color(0xFFE6F1FB);
  static const amber = Color(0xFFE1A137);
  static const amberLight = Color(0xFFFFF2D8);
  static const cream = Color(0xFFF7EEDC);
  static const mint = Color(0xFFDDF4EC);

  static const textDark = Color(0xFFF5F0EA);
  static const textMuted = Color(0xFFB7B2AA);
  static const textFaint = Color(0xFF8E8981);
  static const textInverse = Color(0xFF1A1A1A);
  static const gray = Color(0xFF353532);
}

class AppSizes {
  static const radiusSm = 10.0;
  static const radiusMd = 16.0;
  static const radiusLg = 22.0;
  static const radiusXl = 28.0;
  static const paddingPage = 16.0;
}

class AppStrings {
  static const appName = 'وثّق';
  static const tagline = 'وثّق أضرار ممتلكاتك وطالب بحقك';
  static const propertyTypes = ['منزل', 'محل', 'مدرسة', 'مركبة', 'أرض', 'أخرى'];
  static const propertyIcons = ['🏠', '🏪', '🏫', '🚗', '🌿', '📦'];
  static const damageLevels = ['جزئي', 'كلي', 'هدم'];
  static const organizations = [
    'UNRWA',
    'الهلال الأحمر',
    'وزارة الأشغال',
    'الأمم المتحدة'
  ];
}

class AppConstants {
  static const String appName = AppStrings.appName;
  static const Color primaryColor = AppColors.primary;
  static const Color backgroundColor = AppColors.background;
  static const Color warningBackground = AppColors.amberLight;
  static const Color warningColor = AppColors.amber;
  static const double defaultPadding = AppSizes.paddingPage;
  static const double borderRadius = AppSizes.radiusMd;
}
